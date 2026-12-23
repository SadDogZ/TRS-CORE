import type { User } from '@prisma/client';
import type { Database } from '../shared/types.js';
import { prisma } from '../../../core/db.js';
import { forbidden, notFound } from '../../../core/errors.js';
import { roleCodes, isAdministrator } from '../shared/access/roles.js';
import { actorBase } from '../shared/access/base-access.js';

/** Visibility is broader than write access: employees may read their own card. */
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
  db: Database = prisma,
): Promise<boolean> {
  const roles = await roleCodes(db, actor.id);
  if (isAdministrator(actor, roles)) return true;

  const actorEmployee = await db.employee.findUnique({ where: { userId: actor.id }, select: { id: true } });
  if (actorEmployee?.id === employee.id) return true;

  const active = employee.assignments?.find((assignment) => assignment.activeEmployeeId !== null);
  const scope = await actorBase(db, actor);
  if (roles.includes('MANAGER') && scope !== null && active?.baseId === scope) return true;
  if (roles.includes('COORDINATOR') && actorEmployee && active?.supervisorEmployeeId === actorEmployee.id) return true;
  return false;
}

/** Loads an active employee and verifies visibility; intended for read paths only. */
export async function assertManageableEmployee(actor: User, employeeId: number) {
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: {
      user: { select: { isDeleted: true } },
      assignments: {
        where: { activeEmployeeId: { not: null } },
        select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true },
      },
    },
  });
  if (!employee || employee.user.isDeleted) throw notFound('Сотрудник не найден');
  if (!(await canViewEmployee(actor, employee))) throw forbidden();
  return employee;
}

const ROLE_RANK: Record<string, number> = {
  ADMIN: 4,
  MANAGER: 3,
  COORDINATOR: 2,
  SENIOR_MECHANIC: 2,
  MECHANIC: 1,
  SHOP_FOREMAN: 1,
  SHOP_EMPLOYEE: 1,
  EMPLOYEE: 1,
};

/**
 * Write authorization is distinct from visibility. Self-edits and edits to administrator accounts
 * are denied to non-admins; only managers can manage scoped employee records.
 */
export async function assertCanEditEmployee(actor: User, employeeId: number, db: Database = prisma) {
  const employee = await db.employee.findUnique({
    where: { id: employeeId },
    include: {
      user: {
        select: {
          id: true,
          isDeleted: true,
          systemRoles: {
            where: { revokedAt: null, systemRole: { isActive: true } },
            select: { systemRole: { select: { code: true } } },
          },
        },
      },
      assignments: {
        where: { activeEmployeeId: { not: null } },
        select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true },
      },
    },
  });
  if (!employee || employee.user.isDeleted) throw notFound('Сотрудник не найден');
  if (employee.user.id === actor.id) throw forbidden();

  const roles = await roleCodes(db, actor.id);
  if (isAdministrator(actor, roles)) return employee;
  if (!roles.includes('MANAGER') && !roles.includes('COORDINATOR')) throw forbidden();
  if (employee.user.systemRoles.some(({ systemRole }) => systemRole.code === 'ADMIN')) throw forbidden();
  if (!(await canViewEmployee(actor, employee, db))) throw forbidden();
  return employee;
}

/** Non-admins cannot assign ADMIN or a position at/above their own MANAGER rank. */
export async function assertPositionAssignable(actor: User, positionId: number, db: Database = prisma): Promise<string> {
  const roles = await roleCodes(db, actor.id);
  const position = await db.position.findUnique({ where: { id: positionId }, include: { systemRole: true } });
  if (!position || position.isArchived || !position.systemRole.isActive) throw notFound('Должность не найдена или архивирована');
  if (isAdministrator(actor, roles)) return position.systemRole.code;
  if (!roles.includes('MANAGER')) throw forbidden();
  if (position.systemRole.code === 'ADMIN' || ROLE_RANK[position.systemRole.code] >= ROLE_RANK.MANAGER) throw forbidden();
  return position.systemRole.code;
}

/** Coordinators cannot change position or activation state; managers may only assign lower-ranked positions. */
export async function assertScopedAccountFieldsEditable(
  actor: User,
  input: { positionId?: number; isActive?: boolean },
  db: Database = prisma,
) {
  const roles = await roleCodes(db, actor.id);
  if (isAdministrator(actor, roles)) return;
  if (input.isActive !== undefined && !roles.includes('MANAGER')) throw forbidden();
  if (input.positionId !== undefined) await assertPositionAssignable(actor, input.positionId, db);
}

/** ADMIN may assign any base; managers are limited to their own base. */
export async function assertEmployeeBaseAssignable(actor: User, baseId: number | null | undefined): Promise<void> {
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) return;
  if (!roles.includes('MANAGER')) throw forbidden();
  if (!baseId || (await actorBase(prisma, actor)) !== baseId) throw forbidden();
}
