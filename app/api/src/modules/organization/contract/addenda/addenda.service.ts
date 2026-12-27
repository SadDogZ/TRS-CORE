import { Prisma, type User } from "@prisma/client";
import { badRequest, notFound } from "../../../../core/errors.js";
import { dateOnly } from "../../shared/utils/date-utils.js";
import { audit } from "../../../../core/audit.js";
import { prisma } from "../../../../core/db.js";
import { assertBaseAccess } from "../../shared/access/base-access.js";
import type { AddendumInput } from "./addenda.schemas";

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