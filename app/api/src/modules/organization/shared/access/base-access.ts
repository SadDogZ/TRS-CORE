
/**
 * Модуль: Shared / Access / Base Access
 *
 * Назначение:
 * Определение БПО, закреплённого за сотрудником.
 *
 * Основной механизм:
 * Получает сотрудника по userId, затем находит его активное
 * кадровое назначение через activeEmployeeId.
 *
 * Если сотрудник или активное назначение отсутствуют,
 * возвращает null.
 */

import type { User } from '@prisma/client';
import type { Database } from '../types.js';
import { isAdministrator, roleCodes } from './roles.js';
import { forbidden } from '../../../../core/errors.js';


export async function actorBase(
  tx: Database,
  actor: User,
): Promise<number | null> {
  const employee = await tx.employee.findUnique({
    where: { userId: actor.id },
  });

  if (!employee) return null;

  const assignment = await tx.employeeAssignment.findUnique({
    where: { activeEmployeeId: employee.id },
  });

  return assignment?.baseId ?? null;
}

/**
 * Проверяет доступ пользователя к указанному БПО: администратор имеет общий доступ, менеджер — только к своей базе; иначе выбрасывает ошибку доступа.
 */
export async function assertBaseAccess(tx: Database, actor: User, baseId: number, actorRoles?: string[]) {
  const roles = actorRoles ?? (await roleCodes(tx, actor.id));
  if (isAdministrator(actor, roles)) return;
  if (!roles.includes('MANAGER') || (await actorBase(tx, actor)) !== baseId) throw forbidden();
}
