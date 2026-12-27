import { Prisma, type User } from "@prisma/client";
import type { Database } from "../shared/types.js";
import { dateOnly } from "../shared/utils/date-utils.js";
import { isAdministrator, roleCodes } from "../shared/access/roles.js";
import { currentAssignment } from "../employees/assignments/assignments.service";
import { badRequest, conflict, forbidden, notFound } from "../../../core/errors.js";
import { prisma } from "../../../core/db.js";
import { audit } from "../../../core/audit.js";
import type { WorkAuthorizationInput, WorkExecutionInput } from "./authorization.schemas";

/**
 * Проверяет, разрешено ли пользователю выполнить работу по указанной скважине, типу работ, дате и договорному основанию; возвращает результат проверки и причину отказа.
 */
export async function checkWorkAuthorization(db: Database, actor: User, input: WorkAuthorizationInput) {
  const performedAt = dateOnly(input.performedAt);
  const well = await db.well.findUnique({
    where: { id: input.wellId },
    include: { mine: { include: { base: true } } },
  });
  if (!well?.isActive || !well.mine.isActive || !well.mine.base.isActive) throw notFound('Скважина не найдена или архивирована');
  const actorRoles = await roleCodes(db, actor.id);
  if (!isAdministrator(actor, actorRoles)) {
    const employee = await db.employee.findUnique({ where: { userId: actor.id } });
    const assignment = employee ? await currentAssignment(db, employee.id) : null;
    const isManager = actorRoles.includes('MANAGER') && assignment?.baseId === well.mine.baseId;
    const isCoordinator =
      actorRoles.includes('COORDINATOR') &&
      !!employee &&
      !!(await db.mineCoordinatorAssignment.findFirst({
        where: { mineId: well.mineId, coordinatorId: employee.id, currentMineId: well.mineId },
      }));
    const isBaseStaff = assignment?.baseId === well.mine.baseId && actorRoles.some((role) => role !== 'ADMIN');
    if (!isManager && !isCoordinator && !isBaseStaff) throw forbidden();
  }

  const workType = await db.workType.findUnique({ where: { id: input.workTypeId } });
  if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
  const bases = await db.wellContractBasis.findMany({
    where: {
      wellId: well.id,
      startsAt: { lte: performedAt },
      OR: [{ endsAt: null }, { endsAt: { gte: performedAt } }],
    },
    include: {
      contract: { include: { status: true } },
      addendum: { include: { contract: { include: { status: true } }, status: true } },
    },
    take: 2,
  });
  if (bases.length !== 1) return { authorized: false as const, reason: 'На дату выполнения не найдено единственное договорное основание' };

  const basis = bases[0];
  const contract = basis.contract ?? basis.addendum?.contract;
  if (!contract || contract.baseId !== well.mine.baseId) {
    return { authorized: false as const, reason: 'Договор не относится к базе скважины' };
  }
  if (
    performedAt < contract.startsAt ||
    performedAt > contract.endsAt ||
    !contract.status.isActive ||
    !contract.status.allowsWork
  ) {
    return { authorized: false as const, reason: 'Основной договор не разрешает работы на указанную дату' };
  }
  if (basis.addendum) {
    if (
      performedAt < basis.addendum.startsAt ||
      performedAt > basis.addendum.endsAt ||
      !basis.addendum.status.isActive ||
      !basis.addendum.status.allowsWork
    ) {
      return { authorized: false as const, reason: 'Дополнительное соглашение не действует на указанную дату' };
    }
  }
  const contractPermission = await db.contractWorkPermission.findUnique({
    where: { contractId_workTypeId: { contractId: contract.id, workTypeId: workType.id } },
  });
  const addendumPermission = basis.addendum
    ? await db.addendumWorkPermission.findUnique({
        where: { addendumId_workTypeId: { addendumId: basis.addendum.id, workTypeId: workType.id } },
      })
    : null;
  const effectivePermission = addendumPermission?.isAllowed ?? contractPermission?.isAllowed;
  if (effectivePermission === false) {
    return { authorized: false as const, reason: 'Вид работ запрещён договором или дополнительным соглашением' };
  }
  if (workType.requiresContractPermission && effectivePermission !== true) {
    return { authorized: false as const, reason: 'Вид работ не разрешён договором' };
  }
  return {
    authorized: true as const,
    contractId: contract.id,
    addendumId: basis.addendum?.id ?? null,
    wellId: well.id,
    workTypeId: workType.id,
    performedAt: input.performedAt,
  };
}

/**
 * Публичная точка проверки допуска к выполнению работы; передаёт входные данные во внутреннюю проверку полномочий и договорных условий.
 */
export async function authorizeWork(actor: User, input: WorkAuthorizationInput) {
  return checkWorkAuthorization(prisma, actor, input);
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