
/**
 * Модуль: Employees / Access
 *
 * Назначение:
 * Проверка прав доступа к карточкам сотрудников и кадровым операциям.
 *
 * Основные механизмы:
 * - ADMIN имеет полный доступ.
 * - Сотрудник может просматривать собственную карточку.
 * - MANAGER видит сотрудников своего БПО.
 * - COORDINATOR видит сотрудников, которыми руководит.
 * - Назначать сотрудников на БПО может ADMIN или MANAGER своего БПО.
 *
 * Зависимости:
 * - Общие проверки системных ролей.
 * - Определение БПО пользователя.
 * - Prisma и стандартные ошибки API.
 */

import type { User } from '@prisma/client';
import { prisma } from '../../../core/db.js';
import { forbidden, notFound } from '../../../core/errors.js';
import { roleCodes, isAdministrator } from '../shared/access/roles.js';
import { actorBase } from '../shared/access/base-access.js';
/**
 * Определяет, имеет ли пользователь право просматривать карточку сотрудника.
 *
 * Правила доступа:
 * - ADMIN — все сотрудники.
 * - Сам сотрудник — собственная карточка.
 * - MANAGER — сотрудники своего БПО.
 * - COORDINATOR — сотрудники, непосредственно ему подчинённые.
 *
 * Возвращает boolean, не выбрасывает ошибку при отсутствии доступа.
 */
export async function canViewEmployee(
  actor: User,
  employee: {
    id: number;
    assignments?: {
      baseId: number | null;
      supervisorEmployeeId: number | null;
      activeEmployeeId: number | null;
    }[];
  },
): Promise<boolean> {
  const roles = await roleCodes(prisma, actor.id);

  if (isAdministrator(actor, roles)) return true;

  const actorEmployee = await prisma.employee.findUnique({
    where: { userId: actor.id },
    select: { id: true },
  });

  if (actorEmployee?.id === employee.id) return true;

  const active = employee.assignments?.find(
    (assignment) => assignment.activeEmployeeId !== null,
  );

  const scope = await actorBase(prisma, actor);

  if (roles.includes('MANAGER') && scope !== null && active?.baseId === scope) {
    return true;
  }

  if (roles.includes('COORDINATOR')) {
    if (actorEmployee && active?.supervisorEmployeeId === actorEmployee.id) {
      return true;
    }
  }

  return false;
}
/**
 * Загружает сотрудника и проверяет право инициатора просматривать его карточку.
 *
 * Если сотрудник не найден или удалён — notFound.
 * Если доступ запрещён — forbidden.
 *
 * Возвращает запись сотрудника вместе с текущим назначением.
 */
export async function assertManageableEmployee(
  actor: User,
  employeeId: number,
) {
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: {
      user: { select: { isDeleted: true } },
      assignments: {
        where: { activeEmployeeId: { not: null } },
        select: {
          baseId: true,
          supervisorEmployeeId: true,
          activeEmployeeId: true,
        },
      },
    },
  });

  if (!employee || employee.user.isDeleted) {
    throw notFound('Сотрудник не найден');
  }

  if (!(await canViewEmployee(actor, employee))) {
    throw forbidden();
  }

  return employee;
}
/**
 * Проверяет право назначать сотрудника на указанное БПО.
 *
 * ADMIN — без ограничений.
 * MANAGER — только собственное БПО.
 * Остальные роли — доступ запрещён.
 *
 * Не изменяет кадровое назначение, только проверяет полномочия.
 */
export async function assertEmployeeBaseAssignable(
  actor: User,
  baseId: number | null | undefined,
): Promise<void> {
  const roles = await roleCodes(prisma, actor.id);

  if (isAdministrator(actor, roles)) return;

  if (!roles.includes('MANAGER')) throw forbidden();

  if (!baseId || (await actorBase(prisma, actor)) !== baseId) {
    throw forbidden();
  }
}
