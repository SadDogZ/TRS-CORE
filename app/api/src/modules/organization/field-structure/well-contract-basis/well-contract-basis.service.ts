import { Prisma, type User } from "@prisma/client";
import { randomUUID } from "node:crypto";
import { prisma, type Tx } from "../../../../core/db.js";
import type { BulkWellContractBasisInput, WellContractBasisInput } from "./well-contract-basis.schemas";
import { assertBaseAccess } from "../../shared/access/base-access.js";
import { badRequest, conflict, notFound } from "../../../../core/errors.js";
import { dateOnly } from "../../shared/utils/date-utils.js";
import { audit } from "../../../../core/audit.js";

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