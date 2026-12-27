import { prisma } from "../../../core/db.js";
import { isAdministrator, roleCodes } from "../shared/access/roles.js";
import { Prisma, type User } from "@prisma/client";
import { actorBase, assertBaseAccess } from "../shared/access/base-access.js";
import { notFound, conflict, badRequest } from "../../../core/errors.js";
import { audit, diffOf } from "../../../core/audit.js";
import { dateOnly } from "../shared/utils/date-utils.js";
import type { ContractInput, ContractUpdateInput } from "./contract.schemas";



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
 * Создаёт договор для заказчика и БПО. Проверяет доступ, активность связанных записей и корректность статуса, затем сохраняет договор.
 */
export async function createContract(actor: User, baseId: number, input: ContractInput) {
  return prisma.$transaction(async (tx) => {
    await assertBaseAccess(tx, actor, baseId);
    const [base, customer, status] = await Promise.all([
      tx.base.findUnique({ where: { id: baseId } }),
      tx.customer.findUnique({ where: { id: input.customerId } }),
      tx.contractStatus.findUnique({ where: { id: input.statusId } }),
    ]);
    if (!base?.isActive) throw notFound('База не найдена или архивирована');
    if (!customer?.isActive) throw badRequest('Заказчик не найден или деактивирован');
    if (customer.baseId !== null && customer.baseId !== baseId) throw badRequest('Заказчик закреплён за другой базой');
    if (!status?.isActive) throw badRequest('Статус договора не найден или деактивирован');
    if (status.code === 'ARCHIVED') throw badRequest('Архивация договора выполняется отдельным действием');
    const contract = await tx.contract.create({
      data: {
        baseId,
        customerId: customer.id,
        statusId: status.id,
        number: input.number,
        startsAt: dateOnly(input.startsAt),
        endsAt: dateOnly(input.endsAt),
        createdById: actor.id,
      },
      include: { customer: true, base: true, status: true },
    });
    if (customer.baseId === null) {
      await tx.customer.update({ where: { id: customer.id }, data: { baseId } });
    }
    await audit(tx, { actorId: actor.id, action: 'organization.contract.create', entityType: 'Contract', entityId: contract.id });
    return contract;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

export async function updateContract(actor: User, contractId: number, input: ContractUpdateInput) {
  return prisma.$transaction(async (tx) => {
    const existing = await tx.contract.findUnique({ where: { id: contractId }, include: { customer: true, status: true } });
    if (!existing) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    const [customer, status] = await Promise.all([
      tx.customer.findUnique({ where: { id: input.customerId } }),
      tx.contractStatus.findUnique({ where: { id: input.statusId } }),
    ]);
    if (!customer || (!customer.isActive && customer.id !== existing.customerId)) throw badRequest('Заказчик не найден или деактивирован');
    if (!status || (!status.isActive && status.id !== existing.statusId)) throw badRequest('Статус договора не найден или деактивирован');
    if (status.code === 'ARCHIVED' && existing.status.code !== 'ARCHIVED') throw badRequest('Архивация договора выполняется отдельным действием');

    const startsAt = dateOnly(input.startsAt);
    const endsAt = dateOnly(input.endsAt);
    const bases = await tx.wellContractBasis.findMany({
      where: { contractId },
      select: { startsAt: true, endsAt: true },
    });
    if (bases.some((basis) => basis.startsAt < startsAt || (basis.endsAt !== null && basis.endsAt > endsAt))) {
      throw badRequest('Период договора не может исключать существующие договорные основания');
    }
    const outOfRangeAddendum = await tx.contractAddendum.findFirst({
      where: {
        contractId,
        OR: [{ startsAt: { lt: startsAt } }, { endsAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeAddendum) throw badRequest('Период договора должен включать периоды существующих допсоглашений');
    const outOfRangeAddendumBasis = await tx.wellContractBasis.findFirst({
      where: {
        addendum: { contractId },
        OR: [{ startsAt: { lt: startsAt } }, { endsAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeAddendumBasis) throw badRequest('Период договора не может исключать основания по допсоглашениям');
    const outOfRangeExecution = await tx.workExecution.findFirst({
      where: {
        contractId,
        OR: [{ performedAt: { lt: startsAt } }, { performedAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeExecution) throw badRequest('Период договора не может исключать зарегистрированные работы');

    const updated = await tx.contract.update({
      where: { id: contractId },
      data: {
        customerId: customer.id,
        statusId: status.id,
        number: input.number,
        startsAt,
        endsAt,
      },
      include: { customer: true, base: true, status: true },
    });
    const diff = diffOf(existing, updated, ['number', 'startsAt', 'endsAt']);
    if (existing.customerId !== updated.customerId) {
      diff.customer = {
        from: { id: existing.customerId, name: existing.customer.name },
        to: { id: updated.customerId, name: updated.customer.name },
      };
    }
    if (existing.statusId !== updated.statusId) {
      diff.status = {
        from: { id: existing.statusId, code: existing.status.code, name: existing.status.name },
        to: { id: updated.statusId, code: updated.status.code, name: updated.status.name },
      };
    }
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.update',
      entityType: 'Contract',
      entityId: contractId,
      diff,
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}