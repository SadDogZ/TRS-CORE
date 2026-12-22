import { Prisma, type User } from "@prisma/client";
import { hasSystemRole, isAdministrator, roleCodes } from "../../shared/access/roles.js";
import { diffOf,audit } from "../../../../core/audit.js";
import { prisma } from "../../../../core/db.js";
import { actorBase, assertBaseAccess } from "../../shared/access/base-access.js";
import { badRequest, notFound , forbidden, conflict} from "../../../../core/errors.js";
import type { CustomerObjectCoordinatorAssignmentInput, CustomerObjectInput } from "../../schemas.js";
import { customerScopeBaseIds } from "../customers.service.js";
import { currentAssignment } from "../../employees/assignments/assignments.service.js";
import type {CustomerUpdateInput,CustomerRepresentativeInput} from './object.schemas.js';
import {representativeDedupKey} from '../../shared/constants.js'
import { dateOnly, previousDay, today } from "../../shared/utils/date-utils.js";
import { randomUUID } from "crypto";

/**
 * Обновляет объект заказчика, его договорную привязку, статус и комментарии; проверяет доступ к БПО и корректность договора.
 */
export async function updateCustomerObject(actor: User, customerId: number, objectId: number, input: CustomerObjectInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.customerObject.findFirst({ where: { id: objectId, customerId } });
    if (!existing) throw notFound('Объект заказчика не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    const contract = input.contractId
      ? await tx.contract.findUnique({ where: { id: input.contractId }, select: { id: true, baseId: true } })
      : null;
    if (input.contractId && (!contract || contract.baseId !== existing.baseId)) {
      throw badRequest('Договор должен относиться к базе объекта заказчика');
    }
    const updated = await tx.customerObject.update({
      where: { id: objectId },
      data: {
        contractId: input.contractId ?? null,
        name: input.name,
        relationship: input.relationship,
        comments: input.comments ?? null,
        status: input.status,
        isActive: input.isActive ?? true,
      },
      include: {
        base: { select: { id: true, name: true } },
        contract: { select: { id: true, number: true } },
        coordinatorAssignments: {
          where: { currentCustomerObjectId: { not: null } },
          include: { coordinator: { include: { user: { select: { fullName: true } } } } },
        },
      },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.object.update',
      entityType: 'CustomerObject',
      entityId: objectId,
      diff: diffOf(existing, updated, ['name', 'contractId', 'relationship', 'comments', 'status', 'isActive']),
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}
/**
 * Возвращает месторождения, доступные пользователю, с данными БПО, количеством кустов/скважин и текущими назначениями координаторов.
 */
export async function listMines(actor: User, baseId?: number) {
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) {
    return prisma.mine.findMany({
      where: { ...(baseId && { baseId }) },
      include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } },
      orderBy: [{ baseId: 'asc' }, { name: 'asc' }],
    });
  }
  const employee = await prisma.employee.findUnique({ where: { userId: actor.id } });
  if (roles.includes('MANAGER')) {
    const scope = await actorBase(prisma, actor);
    if (!scope || (baseId !== undefined && baseId !== scope)) throw forbidden();
    return prisma.mine.findMany({ where: { baseId: scope }, include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } }, orderBy: { name: 'asc' } });
  }
  if (roles.includes('COORDINATOR') && employee) {
    return prisma.mine.findMany({
      where: {
        coordinatorAssignments: { some: { coordinatorId: employee.id, currentMineId: { not: null } } },
        ...(baseId && { baseId }),
      },
      include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } },
      orderBy: { name: 'asc' },
    });
  }
  throw forbidden();
}

/**
 * Загружает месторождение и проверяет его активность и право пользователя на просмотр; возвращает найденное месторождение либо выбрасывает ошибку.
 */
async function assertMineReadable(actor: User, mineId: number) {
  const mine = await prisma.mine.findUnique({ where: { id: mineId }, include: { base: true } });
  if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) return mine;
  const employee = await prisma.employee.findUnique({ where: { userId: actor.id } });
  const current = employee ? await currentAssignment(prisma, employee.id) : null;
  const manager = roles.includes('MANAGER') && current?.baseId === mine.baseId;
  const coordinator =
    roles.includes('COORDINATOR') &&
    !!employee &&
    !!(await prisma.mineCoordinatorAssignment.findFirst({
      where: { mineId, coordinatorId: employee.id, currentMineId: mineId },
    }));
  if (!manager && !coordinator) throw forbidden();
  return mine;
}

/**
 * Возвращает скважины выбранного месторождения с действующими договорными основаниями; предварительно проверяет доступ к месторождению.
 */
export async function listWells(actor: User, mineId: number) {
  await assertMineReadable(actor, mineId);
  return prisma.well.findMany({
    where: { mineId },
    include: { contractBases: { where: { currentWellId: { not: null } }, include: { contract: true, addendum: true } } },
    orderBy: { name: 'asc' },
  });
}

/**
 * Возвращает работы заказчика, связанные со скважиной, предварительно проверяя активность скважины, месторождения, БПО и доступ пользователя.
 */
export async function listCustomerSiteWorksForWell(actor: User, wellId: number) {
  const well = await prisma.well.findUnique({
    where: { id: wellId },
    include: { mine: { select: { baseId: true, isActive: true, base: { select: { isActive: true } } } } },
  });
  if (!well?.isActive || !well.mine.isActive || !well.mine.base.isActive) throw notFound('Скважина не найдена или архивирована');
  await assertBaseAccess(prisma, actor, well.mine.baseId);
  const works = await prisma.customerSiteWork.findMany({
    where: { wellId },
    include: { customer: { select: { id: true, name: true } } },
    orderBy: [{ startsAt: 'desc' }, { id: 'desc' }],
  });
  return works.map((work) => ({
    id: work.id,
    name: work.name,
    customer: work.customer,
    startsAt: work.startsAt.toISOString().slice(0, 10),
    expectedEndAt: work.expectedEndAt.toISOString().slice(0, 10),
  }));
}

/** Договоры рабочей области: администратор видит все базы, менеджер — свою, остальные — пустой список. */
export async function listWorkspaceContracts(actor: User, includeArchived = false) {
  const roles = await roleCodes(prisma, actor.id);
  const baseId = isAdministrator(actor, roles) ? null : roles.includes('MANAGER') ? await actorBase(prisma, actor) : -1;
  return prisma.contract.findMany({
    where: {
      ...(baseId === null ? {} : { baseId: baseId ?? -1 }),
      ...(includeArchived ? {} : { status: { code: { not: 'ARCHIVED' } } }),
    },
    include: { customer: true, base: true, status: true, addenda: { include: { status: true } } },
    orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
  });
}

/**
 * Возвращает договоры указанного БПО с заказчиком, статусом и допсоглашениями; проверяет доступ к БПО и по умолчанию исключает архивные записи.
 */
export async function listContracts(actor: User, baseId: number, includeArchived = false) {
  await assertBaseAccess(prisma, actor, baseId);
  return prisma.contract.findMany({
    where: { baseId, ...(includeArchived ? {} : { status: { code: { not: 'ARCHIVED' } } }) },
    include: { customer: true, base: true, status: true, addenda: { include: { status: true } } },
    orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
  });
}

/** Архивирует договор: переводит его в статус ARCHIVED, не удаляя записи. Предупреждает о незавершённых работах, но не блокирует операцию. */
export async function archiveContract(actor: User, contractId: number) {
  return prisma.$transaction(async (tx) => {
    const existing = await tx.contract.findUnique({ where: { id: contractId }, include: { status: true } });
    if (!existing) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    if (existing.status.code === 'ARCHIVED') return existing;
    const archivedStatus = await tx.contractStatus.findUnique({ where: { code: 'ARCHIVED' } });
    if (!archivedStatus) throw conflict('Статус ARCHIVED не настроен в справочнике статусов договора');
    const openWork = await tx.workExecution.count({ where: { contractId, status: { code: { in: ['PLANNED', 'IN_PROGRESS'] } } } });
    const updated = await tx.contract.update({ where: { id: contractId }, data: { statusId: archivedStatus.id }, include: { customer: true, base: true, status: true } });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.archive',
      entityType: 'Contract',
      entityId: contractId,
      diff: { status: { from: existing.status.code, to: 'ARCHIVED' } },
    });
    return { ...updated, hadOpenWork: openWork > 0 };
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Возвращает заказчиков, связанных с доступными пользователю БПО, договорами или объектами заказчика.
 */
export async function listCustomers(actor: User) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  return prisma.customer.findMany({
    where: {
      isActive: true,
      ...(isAdministrator(actor, roles)
        ? {}
        : {
            OR: [
              { baseId: { in: baseIds } },
              { contracts: { some: { baseId: { in: baseIds } } } },
              { objects: { some: { baseId: { in: baseIds }, isActive: true } } },
            ],
          }),
    },
    orderBy: { name: 'asc' },
  });
}

/**
 * Формирует справочник заказчиков с учётом области доступа и необязательного поискового запроса.
 */
export async function listCustomerDirectory(actor: User, search?: string) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  const term = search?.trim();
  const items = await prisma.customer.findMany({
    where: {
      ...(term
        ? {
            OR: [
              { name: { contains: term } },
              { code: { contains: term } },
              { address: { contains: term } },
            ],
          }
        : {}),
      ...(isAdministrator(actor, roles)
        ? {}
        : {
            OR: [
              { baseId: { in: baseIds } },
              { contracts: { some: { baseId: { in: baseIds } } } },
              { objects: { some: { baseId: { in: baseIds } } } },
            ],
          }),
    },
    include: {
      contracts: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        select: { id: true },
      },
      objects: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        select: { id: true },
      },
    },
    orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
  });
  return items.map((item) => ({
    id: item.id,
    name: item.name,
    code: item.code,
    address: item.address,
    comments: item.comments,
    status: item.isActive ? 'ACTIVE' : 'INACTIVE',
    objectsCount: item.objects.length,
    contractsCount: item.contracts.length,
  }));
}

/**
 * Возвращает подробную карточку заказчика: представителей, договоры, объекты и закреплённых координаторов; ограничивает данные областью доступа пользователя.
 */
export async function getCustomerDetails(actor: User, customerId: number) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  const customer = await prisma.customer.findUnique({
    where: { id: customerId },
    include: {
      representatives: { orderBy: [{ fullName: 'asc' }, { id: 'asc' }] },
      contracts: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        include: { status: true, base: { select: { id: true, name: true } } },
        orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
      },
      objects: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        include: {
          base: { select: { id: true, name: true } },
          contract: { select: { id: true, number: true } },
          coordinatorAssignments: {
            where: { currentCustomerObjectId: { not: null } },
            include: { coordinator: { include: { user: { select: { fullName: true } } } } },
          },
        },
        orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
      },
    },
  });
  if (!customer) throw notFound('Заказчик не найден');
  if (!isAdministrator(actor, roles)) {
    const visible = customer.baseId && baseIds.includes(customer.baseId)
      || customer.contracts.length > 0
      || customer.objects.length > 0;
    if (!visible) throw forbidden();
  }
  return customer;
}

/**
 * Возвращает полный список заказчиков для административного интерфейса с сортировкой по активности и названию.
 */
export async function listAdminCustomers() {
  return prisma.customer.findMany({ orderBy: [{ isActive: 'desc' }, { name: 'asc' }] });
}

/**
 * Изменяет данные заказчика. Проверяет роль и доступ к заказчику, выполняет обновление в транзакции и записывает изменения в аудит.
 */
export async function updateCustomer(actor: User, customerId: number, input: CustomerUpdateInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.customer.findUnique({ where: { id: customerId } });
    if (!existing) throw notFound('Заказчик не найден');
    if (!isAdministrator(actor, roles)) {
      const scopeBase = await actorBase(tx, actor);
      const inScope = scopeBase !== null && (
        existing.baseId === scopeBase
        || await tx.contract.count({ where: { customerId, baseId: scopeBase } }) > 0
        || await tx.customerObject.count({ where: { customerId, baseId: scopeBase } }) > 0
      );
      if (!inScope) throw forbidden();
    }
    const updated = await tx.customer.update({ where: { id: customerId }, data: input });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.update',
      entityType: 'Customer',
      entityId: customerId,
      diff: diffOf(existing, updated, ['name', 'code', 'address', 'comments', 'isActive']),
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Создаёт или обновляет представителя заказчика по ключу уникальности контактных данных; проверяет полномочия и фиксирует операцию в аудите.
 */
export async function createCustomerRepresentative(actor: User, customerId: number, input: CustomerRepresentativeInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  const dedupKey = representativeDedupKey(input);
  try {
    return await prisma.$transaction(async (tx) => {
      const customer = await tx.customer.findUnique({ where: { id: customerId }, select: { id: true, baseId: true } });
      if (!customer) throw notFound('Заказчик не найден');
      if (!isAdministrator(actor, roles)) {
        const scopeBase = await actorBase(tx, actor);
        if (!scopeBase || (customer.baseId !== null && customer.baseId !== scopeBase)) throw forbidden();
      }
      const representative = await tx.customerRepresentative.upsert({
        where: { customerId_dedupKey: { customerId, dedupKey } },
        update: {
          fullName: input.fullName,
          phone: input.phone ?? null,
          email: input.email ?? null,
          relationship: input.relationship ?? null,
          comments: input.comments ?? null,
        },
        create: {
          customerId,
          fullName: input.fullName,
          phone: input.phone ?? null,
          email: input.email ?? null,
          relationship: input.relationship ?? null,
          comments: input.comments ?? null,
          dedupKey,
        },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.customer.representative.upsert',
        entityType: 'CustomerRepresentative',
        entityId: representative.id,
      });
      return representative;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Представитель уже создан параллельно; обновите список');
    }
    throw error;
  }
}

/**
 * Изменяет контактные и справочные данные представителя конкретного заказчика; проверяет принадлежность записи и права пользователя.
 */
export async function updateCustomerRepresentative(actor: User, customerId: number, representativeId: number, input: CustomerRepresentativeInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  const dedupKey = representativeDedupKey(input);
  return prisma.$transaction(async (tx) => {
    const existing = await tx.customerRepresentative.findFirst({ where: { id: representativeId, customerId } });
    if (!existing) throw notFound('Представитель заказчика не найден');
    if (!isAdministrator(actor, roles)) {
      const scopeBase = await actorBase(tx, actor);
      const customer = await tx.customer.findUnique({ where: { id: customerId }, select: { baseId: true } });
      if (!scopeBase || (customer?.baseId !== null && customer?.baseId !== scopeBase)) throw forbidden();
    }
    const updated = await tx.customerRepresentative.update({
      where: { id: representativeId },
      data: {
        fullName: input.fullName,
        phone: input.phone ?? null,
        email: input.email ?? null,
        relationship: input.relationship ?? null,
        comments: input.comments ?? null,
        dedupKey,
      },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.representative.update',
      entityType: 'CustomerRepresentative',
      entityId: representativeId,
      diff: diffOf(existing, updated, ['fullName', 'phone', 'email', 'relationship', 'comments']),
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Создаёт объект заказчика и связывает его с БПО и, при наличии, договором. Проверяет соответствие договора базе и записывает событие аудита.
 */
export async function createCustomerObject(actor: User, customerId: number, input: CustomerObjectInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const customer = await tx.customer.findUnique({ where: { id: customerId }, select: { id: true, baseId: true } });
    if (!customer) throw notFound('Заказчик не найден');
    const managerBase = roles.includes('MANAGER') ? await actorBase(tx, actor) : null;
    if (roles.includes('MANAGER') && !managerBase) throw forbidden();
    const baseId = managerBase ?? customer.baseId;
    if (!baseId) throw badRequest('Сначала назначьте заказчику базу через менеджера или укажите договор своей базы');
    const contract = input.contractId
      ? await tx.contract.findUnique({ where: { id: input.contractId }, select: { id: true, baseId: true } })
      : null;
    if (input.contractId && (!contract || contract.baseId !== baseId)) {
      throw badRequest('Договор должен относиться к базе объекта заказчика');
    }
    const created = await tx.customerObject.create({
      data: {
        customerId,
        baseId,
        contractId: input.contractId ?? null,
        name: input.name,
        relationship: input.relationship,
        comments: input.comments ?? null,
        status: input.status,
        isActive: input.isActive ?? true,
      },
      include: { base: { select: { id: true, name: true } }, contract: { select: { id: true, number: true } } },
    });
    if (customer.baseId === null) {
      await tx.customer.update({ where: { id: customerId }, data: { baseId } });
    }
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.object.create',
      entityType: 'CustomerObject',
      entityId: created.id,
    });
    return created;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}
/**
 * Назначает координатора на объект заказчика с ведением истории периодов. Проверяет активность объекта, роль координатора, его БПО и дату назначения.
 */
export async function assignCustomerObjectCoordinator(actor: User, objectId: number, input: CustomerObjectCoordinatorAssignmentInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  try {
    return await prisma.$transaction(async (tx) => {
      const customerObject = await tx.customerObject.findUnique({ where: { id: objectId } });
      if (!customerObject || !customerObject.isActive) throw notFound('Объект заказчика не найден или архивирован');
      await assertBaseAccess(tx, actor, customerObject.baseId);
      const coordinator = await tx.employee.findUnique({
        where: { id: input.coordinatorEmployeeId },
        include: { user: { select: { isActive: true, isDeleted: true } } },
      });
      const assignment = coordinator ? await currentAssignment(tx, coordinator.id) : null;
      if (
        !coordinator
        || !coordinator.user.isActive
        || coordinator.user.isDeleted
        || !assignment
        || assignment.baseId !== customerObject.baseId
        || assignment.track !== 'TRS'
        || !(await hasSystemRole(tx, coordinator.userId, 'COORDINATOR'))
      ) {
        throw badRequest('Координатор должен иметь действующее назначение TRS на базу объекта заказчика');
      }
      if (input.startsAt > today()) throw badRequest('Будущие назначения пока не поддерживаются');
      const existing = await tx.customerObjectCoordinatorAssignment.findUnique({ where: { currentCustomerObjectId: objectId } });
      if (existing && input.startsAt <= existing.startsAt.toISOString().slice(0, 10)) {
        throw badRequest('Дата нового назначения должна быть позже текущего');
      }
      if (existing?.coordinatorId === coordinator.id) throw conflict('Этот координатор уже закреплён за объектом');
      const operationId = randomUUID();
      if (existing) {
        await tx.customerObjectCoordinatorAssignment.update({
          where: { id: existing.id },
          data: { endsAt: previousDay(input.startsAt), currentCustomerObjectId: null },
        });
      }
      const created = await tx.customerObjectCoordinatorAssignment.create({
        data: {
          customerObjectId: objectId,
          coordinatorId: coordinator.id,
          startsAt: dateOnly(input.startsAt),
          currentCustomerObjectId: objectId,
          operationId,
          comment: input.comment ?? null,
          createdById: actor.id,
        },
        include: {
          coordinator: { include: { user: { select: { fullName: true } } } },
          customerObject: { select: { id: true, name: true } },
        },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.customer.object.coordinator.assign',
        entityType: 'CustomerObjectCoordinatorAssignment',
        entityId: created.id,
      });
      return created;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Назначение координатора объекта изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}