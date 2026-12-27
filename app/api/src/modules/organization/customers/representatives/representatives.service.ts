import { Prisma, type User } from "@prisma/client";
import { isAdministrator, roleCodes } from "../../shared/access/roles.js";
import { prisma } from "../../../../core/db.js";
import { representativeDedupKey } from "../../shared/constants.js";
import { conflict, forbidden, notFound } from "../../../../core/errors.js";
import { audit, diffOf } from "../../../../core/audit.js";
import { actorBase } from "../../shared/access/base-access.js";
import type { CustomerRepresentativeInput } from "../objects/object.schemas";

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