
/**
 * Модуль: Shared / Access / Roles
 *
 * Назначение:
 * Получение активных системных ролей пользователя.
 *
 * Основные механизмы:
 * - Учитываются только действующие назначения ролей.
 * - Учитываются только активные системные роли.
 * - MANAGER автоматически получает эффективную роль COORDINATOR.
 *
 * Используется сервисами для проверки полномочий.
 */

import type { User } from '@prisma/client';
import type { Database } from '../types.js';
import type { Tx } from '../../../../core/db.js';



export async function roleCodes(tx: Database, userId: number): Promise<string[]> {
  const grants = await tx.userSystemRole.findMany({
    where: {
      userId,
      revokedAt: null,
      systemRole: { isActive: true },
    },
    select: {
      systemRole: { select: { code: true } },
    },
  });

  const codes = grants.map((grant) => grant.systemRole.code);

  if (codes.includes('MANAGER') && !codes.includes('COORDINATOR')) {
    codes.push('COORDINATOR');
  }

  return codes;
}

export function isAdministrator(_actor: User, roles: string[]): boolean {
  return roles.includes('ADMIN');
}

/**
 * Проверяет, назначена ли пользователю указанная системная роль.
 */
export async function hasSystemRole(tx: Tx, userId: number, code: string) {
  return (await roleCodes(tx, userId)).includes(code);
}

