import { Prisma,type User } from '@prisma/client';
import type { ContractPermissionInput } from './contract-permissions.schemas';
import { prisma } from '../../../../core/db.js';
import { assertBaseAccess } from '../../shared/access/base-access.js';
import { badRequest, notFound } from '../../../../core/errors.js';
import { audit } from '../../../../core/audit.js';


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