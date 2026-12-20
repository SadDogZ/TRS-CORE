import { randomUUID } from 'node:crypto';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { Prisma,type User } from '@prisma/client';
import { PHOTO_MAX_BYTES, PHOTO_TYPES, todayInTimezone, SYSTEM_ROLE_DIRECTORY, SYSTEM_ROLE_CODES } from '@app/shared';
import { prisma, type Tx } from '../../core/db.js';
import { config } from '../../core/config.js';
import { badRequest, conflict, forbidden, notFound } from '../../core/errors.js';
import { audit, diffOf } from '../../core/audit.js';
import { syncPositionSystemRole } from './employees/roles/position-roles.service.js';
import {actorBase, assertBaseAccess} from './shared/access/base-access.js';
import {hasSystemRole, isAdministrator, roleCodes} from './shared/access/roles.js';
import { canViewEmployee,assertManageableEmployee} from './employees/employees.access.js';
import {assignEmployeeInTransaction, currentAssignment} from './employees/assignments/assignments.service.js'
import {type ContractDocumentMime, type Database} from "./shared/types.js"
import type {
  AccountRolesInput,
  AddendumInput,
  AssignmentInput,
  BaseInput,
  BaseUpdateInput,
  BulkWellContractBasisInput,
  ContractInput,
  ContractUpdateInput,
  ContractPermissionInput,
  CustomerObjectCoordinatorAssignmentInput,
  CustomerObjectInput,
  CustomerInput,
  CustomerRepresentativeInput,
  CustomerUpdateInput,
  EmployeeProfileInput,
  MineCoordinatorInput,
  MineInput,
  PadInput,
  PadUpdateInput,
  StatusCatalogInput,
  StatusCatalogUpdateInput,
  WellInput,
  WellContractBasisInput,
  WorkAuthorizationInput,
  WorkExecutionInput,
  WorkTypeInput,
  WorkTypeUpdateInput,
} from './schemas.js';
import { ASSIGNMENT_STATUSES, CONTRACT_DOCUMENT_EXTENSIONS, EXCLUSIVE_ORG_ROLES, EXPECTED_SUPERVISOR, INITIAL_BASES, INITIAL_POSITIONS, INITIAL_WORK_TYPES, representativeDedupKey, WORKFLOW_STATUSES } from './shared/constants.js';
import { dateOnly, previousDay,today } from './shared/utils/date-utils.js';
import { notifyUsers } from './shared/notifications/notifications.service.js';
import { ensureEmployeeAndLegacyRole } from './employees/employees.service.js';
import { customerScopeBaseIds } from './customers/customers.service.js';
import { assertMineReadable } from './field-structure/mines.service.js';
import { checkWorkAuthorization } from './work-execution/authorization.service.js';

/**
 * Создаёт дополнительное соглашение к договору после проверки доступа, существования договора и корректности статуса и дат.
 */
export async function createAddendum(actor: User, contractId: number, input: AddendumInput) {
  return prisma.$transaction(async (tx) => {
    const contract = await tx.contract.findUnique({ where: { id: contractId } });
    if (!contract) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, contract.baseId);
    const status = await tx.addendumStatus.findUnique({ where: { id: input.statusId } });
    if (!status?.isActive) throw badRequest('Статус дополнительного соглашения не найден или деактивирован');
    const addendum = await tx.contractAddendum.create({
      data: {
        contractId,
        statusId: input.statusId,
        number: input.number,
        startsAt: dateOnly(input.startsAt),
        endsAt: dateOnly(input.endsAt),
        description: input.description,
        createdById: actor.id,
      },
      include: { contract: true, status: true },
    });
    await audit(tx, { actorId: actor.id, action: 'organization.addendum.create', entityType: 'ContractAddendum', entityId: addendum.id });
    return addendum;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Добавляет новый тип работ в справочник. Операция доступна администратору и записывается в аудит.
 */
export async function createWorkType(actor: User, input: WorkTypeInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const workType = await tx.workType.create({ data: input });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.workType.create',
      entityType: 'WorkType',
      entityId: workType.id,
      diff: { code: { from: null, to: workType.code }, name: { from: null, to: workType.name } },
    });
    return workType;
  });
}

/**
 * Назначает или обновляет разрешение на выполнение конкретного типа работ в рамках договора либо дополнительного соглашения.
 */
export async function setContractPermission(
  actor: User,
  contractId: number,
  input: ContractPermissionInput,
  addendumId?: number,
) {
  return prisma.$transaction(async (tx) => {
    let contractIdForPermission = contractId;
    if (addendumId) {
      const addendum = await tx.contractAddendum.findUnique({
        where: { id: addendumId },
        include: { contract: true },
      });
      if (!addendum || addendum.contractId !== contractId) throw notFound('Дополнительное соглашение не найдено в этом договоре');
      await assertBaseAccess(tx, actor, addendum.contract.baseId);
      const workType = await tx.workType.findUnique({ where: { id: input.workTypeId } });
      if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
      const where = { addendumId_workTypeId: { addendumId, workTypeId: input.workTypeId } };
      const previous = await tx.addendumWorkPermission.findUnique({ where });
      const permission = await tx.addendumWorkPermission.upsert({
        where,
        update: { isAllowed: input.isAllowed },
        create: { addendumId, workTypeId: input.workTypeId, isAllowed: input.isAllowed },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.addendum.permission',
        entityType: 'AddendumWorkPermission',
        entityId: permission.id,
        diff: { isAllowed: { from: previous?.isAllowed ?? null, to: permission.isAllowed } },
      });
      return permission;
    }

    const contract = await tx.contract.findUnique({ where: { id: contractIdForPermission } });
    if (!contract) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, contract.baseId);
    const workType = await tx.workType.findUnique({ where: { id: input.workTypeId } });
    if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
    const where = { contractId_workTypeId: { contractId: contractIdForPermission, workTypeId: input.workTypeId } };
    const previous = await tx.contractWorkPermission.findUnique({ where });
    const permission = await tx.contractWorkPermission.upsert({
      where,
      update: { isAllowed: input.isAllowed },
      create: { contractId: contractIdForPermission, workTypeId: input.workTypeId, isAllowed: input.isAllowed },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.permission',
      entityType: 'ContractWorkPermission',
      entityId: permission.id,
      diff: { isAllowed: { from: previous?.isAllowed ?? null, to: permission.isAllowed } },
    });
    return permission;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Назначает скважине договорное основание на указанный период внутри транзакции. Проверяет доступ, пересечения периодов и соответствие договора/допсоглашения месторождению.
 */
async function assignWellBasisInTransaction(tx: Tx, actor: User, wellId: number, input: WellContractBasisInput) {
  const well = await tx.well.findUnique({ where: { id: wellId }, include: { mine: true } });
  if (!well?.isActive || !well.mine.isActive) throw notFound('Скважина или месторождение не найдены');
  await assertBaseAccess(tx, actor, well.mine.baseId);

  const startsAt = dateOnly(input.startsAt);
  const endsAt = input.endsAt ? dateOnly(input.endsAt) : null;
  const overlap = await tx.wellContractBasis.findFirst({
    where: {
      wellId,
      startsAt: { lte: endsAt ?? new Date('9999-12-31T00:00:00.000Z') },
      OR: [{ endsAt: null }, { endsAt: { gte: startsAt } }],
    },
  });
  if (overlap) throw conflict('У скважины уже есть договорное основание на пересекающийся период');

  const contractId = input.contractId ?? null;
  const addendumId = input.addendumId ?? null;
  if (contractId) {
    const contract = await tx.contract.findUnique({ where: { id: contractId } });
    if (!contract || contract.baseId !== well.mine.baseId) throw badRequest('Договор должен относиться к базе скважины');
    if (startsAt < contract.startsAt || (endsAt && endsAt > contract.endsAt)) throw badRequest('Период основания должен входить в период договора');
  } else if (addendumId) {
    const addendum = await tx.contractAddendum.findUnique({ where: { id: addendumId }, include: { contract: true } });
    if (!addendum || addendum.contract.baseId !== well.mine.baseId) {
      throw badRequest('Дополнительное соглашение должно относиться к договору базы скважины');
    }
    if (startsAt < addendum.startsAt || (endsAt && endsAt > addendum.endsAt)) {
      throw badRequest('Период основания должен входить в период дополнительного соглашения');
    }
  }
  const basis = await tx.wellContractBasis.create({
    data: {
      wellId,
      contractId,
      addendumId,
      currentWellId: endsAt === null ? wellId : null,
      startsAt,
      endsAt,
      operationId: randomUUID(),
    },
  });
  await audit(tx, { actorId: actor.id, action: 'organization.well.contractBasis', entityType: 'WellContractBasis', entityId: basis.id });
  return basis;
}

/**
 * Назначает одно договорное основание скважине в Serializable-транзакции; обрабатывает конфликты параллельного изменения.
 */
export async function assignWellBasis(actor: User, wellId: number, input: WellContractBasisInput) {
  try {
    return await prisma.$transaction((tx) => assignWellBasisInTransaction(tx, actor, wellId, input), {
      isolationLevel: Prisma.TransactionIsolationLevel.Serializable,
    });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Договорное основание изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Массово назначает одинаковое договорное основание выбранным скважинам в одной Serializable-транзакции.
 */
export async function assignWellBases(actor: User, input: BulkWellContractBasisInput) {
  try {
    return await prisma.$transaction(async (tx) => {
      const results = [];
      for (const wellId of input.wellIds) {
        results.push(await assignWellBasisInTransaction(tx, actor, wellId, input.basis));
      }
      return results;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Договорное основание изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Регистрирует факт выполнения работы. Повторно проверяет допуск, сверяет скважину, заказчика, договор, статус и ответственных, затем сохраняет запись и связанные данные.
 */
export async function recordWork(actor: User, input: WorkExecutionInput) {
  try {
    return await prisma.$transaction(async (tx) => {
      const authorization = await checkWorkAuthorization(tx, actor, input);
      if (!authorization.authorized) throw badRequest(authorization.reason);
      if (input.customerSiteWorkId != null) {
        const [siteWork, contract] = await Promise.all([
          tx.customerSiteWork.findUnique({ where: { id: input.customerSiteWorkId }, select: { wellId: true, customerId: true } }),
          tx.contract.findUnique({ where: { id: authorization.contractId }, select: { customerId: true } }),
        ]);
        if (!siteWork || siteWork.wellId !== input.wellId || siteWork.customerId !== contract?.customerId) {
          throw badRequest('Работа на объекте должна относиться к той же скважине и заказчику');
        }
      }
      const status = await tx.workStatus.findUnique({ where: { id: input.statusId } });
      if (!status?.isActive) throw badRequest('Статус выполнения работ не найден или деактивирован');
      const responsibleIds = [...new Set(input.responsibleEmployeeIds ?? [])];
      const employees = responsibleIds.length
        ? await tx.employee.findMany({ where: { id: { in: responsibleIds } }, select: { id: true } })
        : [];
      if (employees.length !== responsibleIds.length) throw badRequest('Один или несколько ответственных сотрудников не найдены');
      const execution = await tx.workExecution.create({
        data: {
          wellId: input.wellId,
          customerSiteWorkId: input.customerSiteWorkId ?? null,
          workTypeId: input.workTypeId,
          contractId: authorization.contractId,
          addendumId: authorization.addendumId,
          performedAt: dateOnly(input.performedAt),
          statusId: status.id,
          description: input.description ?? null,
          createdById: actor.id,
          responsible: { create: responsibleIds.map((employeeId) => ({ employeeId })) },
        },
        include: { well: true, workType: true, status: true, responsible: { include: { employee: { include: { user: { select: { fullName: true } } } } } } },
      });
      await audit(tx, { actorId: actor.id, action: 'organization.work.record', entityType: 'WorkExecution', entityId: execution.id });
      return execution;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2034') {
      throw conflict('Условия выполнения работ изменились параллельно; повторно проверьте разрешение');
    }
    throw error;
  }
}



/**
 * Возвращает историю организационных изменений сотрудника и его кадровых назначений после проверки существования карточки и доступа.
 */
export async function employeeHistory(actor: User, employeeId: number) {
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: { assignments: { select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true } } },
  });
  if (!employee) throw notFound('Карточка сотрудника не найдена');
  if (!(await canViewEmployee(actor, employee))) throw forbidden();
  const changes = await prisma.organizationChange.findMany({
    where: { employeeId },
    include: { actor: { select: { id: true, fullName: true } } },
    orderBy: { createdAt: 'desc' },
  });
  return changes;
}

/**
 * Возвращает справочник системных ролей, отсортированный по коду.
 */
export async function listRoles() {
  return prisma.systemRole.findMany({ orderBy: { code: 'asc' } });
}

/**
 * Возвращает активные должности вместе с привязанными системными ролями, отсортированные по порядку отображения.
 */
export async function listPositions() {
  const items = await prisma.position.findMany({
    where: { isArchived: false },
    include: { systemRole: { select: { id: true, code: true, name: true, isActive: true } } },
    orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }],
  });
  return items.map(({ systemRole, ...position }) => ({ ...position, systemRole }));
}


