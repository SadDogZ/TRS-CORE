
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

import type { PrismaClient, User } from '@prisma/client';
import type { Tx } from '../../../../core/db.js';

type Database = Tx | PrismaClient;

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
