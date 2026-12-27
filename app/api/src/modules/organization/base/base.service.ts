import type { User } from "@prisma/client";
import { prisma } from "../../../core/db.js";
import { isAdministrator, roleCodes } from "../shared/access/roles.js";
import { actorBase } from "../shared/access/base-access.js";
import { forbidden,notFound,conflict } from "../../../core/errors.js";
import type { BaseInput, BaseUpdateInput } from "./base.schemas";
import { audit,diffOf } from "../../../core/audit.js";

/**
 * Возвращает список БПО в пределах прав пользователя: администратору — все, менеджеру — свою базу.
 */
export async function listBases(actor: User) {
  const roles = await roleCodes(prisma, actor.id);
  const where =
    isAdministrator(actor, roles) ? {} : roles.includes('MANAGER') ? { id: (await actorBase(prisma, actor)) ?? -1 } : { id: -1 };
  return prisma.base.findMany({ where, orderBy: { name: 'asc' } });
}

/**
 * Создаёт БПО. Операция доступна только администратору и фиксируется в журнале аудита.
 */
export async function createBase(actor: User, input: BaseInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const base = await tx.base.create({
      data: { name: input.name, code: input.code ?? null, createdById: actor.id },
    });
    await audit(tx, { actorId: actor.id, action: 'base.create', entityType: 'Base', entityId: base.id });
    return base;
  });
}
/**
 * Изменяет данные БПО. Перед архивированием проверяет отсутствие действующих назначений сотрудников, активных месторождений и рабочих договоров.
 */
export async function updateBase(actor: User, baseId: number, input: BaseUpdateInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.base.findUnique({ where: { id: baseId } });
    if (!existing) throw notFound('База не найдена');
    if (input.isActive === false && existing.isActive) {
      const [assignments, mines, contracts] = await Promise.all([
        tx.employeeAssignment.count({ where: { baseId, activeEmployeeId: { not: null } } }),
        tx.mine.count({ where: { baseId, isActive: true } }),
        tx.contract.count({ where: { baseId, status: { isActive: true, allowsWork: true } } }),
      ]);
      if (assignments || mines || contracts) throw conflict('Нельзя архивировать базу с действующими назначениями, месторождениями или договорами');
    }
    const updated = await tx.base.update({ where: { id: baseId }, data: input });
    await audit(tx, {
      actorId: actor.id,
      action: 'base.update',
      entityType: 'Base',
      entityId: baseId,
      diff: diffOf(existing, updated, ['name', 'code', 'isActive']),
    });
    return updated;
  });
}
