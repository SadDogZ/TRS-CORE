
/**
 * Модуль: Organization / Employees
 *
 * Назначение:
 * Управление карточками сотрудников и их профилями.
 *
 * Основные механизмы:
 * - Получение списка сотрудников.
 * - Получение карточки сотрудника.
 * - Обновление профиля сотрудника.
 *
 * Архитектура:
 * - Проверки доступа находятся в employees.access.ts.
 * - Кадровые назначения находятся в assignments/.
 * - Управление системными ролями находится в roles/.
 * - История изменений находится в history/.
 *
 * Важно:
 * Старый organization.service.ts пока остаётся рабочим.
 * Перенос выполняется постепенно.
 */

import { Prisma,type User } from '@prisma/client';
import { prisma, type Tx } from '../../../core/db.js';
import { badRequest, conflict, forbidden,notFound } from '../../../core/errors.js';
import { roleCodes,isAdministrator } from '../shared/access/roles.js';
import { audit, diffOf } from '../../../core/audit.js';
import { currentAssignment } from './assignments/assignments.service.js';
import { assertCanEditEmployee, canViewEmployee } from './employees.access.js';
import type {EmployeeProfileInput} from './employees.schemas.js';
import { dateOnly, previousDay, today } from '../shared/utils/date-utils.js';
import { randomUUID } from 'crypto';
import { syncPositionSystemRole } from '../employees/roles/position-roles.service.js';

export async function listEmployees(actor: User) {
  const roles = await roleCodes(prisma, actor.id);
  const employee = await prisma.employee.findUnique({ where: { userId: actor.id } });
  const current = employee ? await currentAssignment(prisma, employee.id) : null;
  let where: Prisma.EmployeeWhereInput = {};
  if (isAdministrator(actor, roles)) {
    where = { user: { isDeleted: false } };
  } else if (roles.includes('MANAGER') && current?.baseId) {
    where = { user: { isDeleted: false }, assignments: { some: { activeEmployeeId: { not: null }, baseId: current.baseId } } };
  } else if (roles.includes('COORDINATOR') && employee) {
    where = { user: { isDeleted: false }, assignments: { some: { activeEmployeeId: { not: null }, supervisorEmployeeId: employee.id } } };
  } else if (roles.includes('SENIOR_MECHANIC') && employee) {
    where = { user: { isDeleted: false }, assignments: { some: { activeEmployeeId: { not: null }, track: 'R_AND_M', supervisorEmployeeId: employee.id } } };
  } else {
    throw forbidden();
  }
  return prisma.employee.findMany({
    where,
    include: {
      user: {
        select: {
          id: true,
          fullName: true,
          login: true,
          phone: true,
          email: true,
          isActive: true,
          isDeleted: true,
          systemRoles: { where: { revokedAt: null, systemRole: { isActive: true } }, include: { systemRole: true } },
        },
      },
      assignments: {
        where: { activeEmployeeId: { not: null } },
        include: { position: true, base: true, status: true, supervisor: { include: { user: { select: { fullName: true } } } }, manager: { include: { user: { select: { fullName: true } } } } },
      },
      mineAssignments: {
        where: { currentMineId: { not: null } },
        include: { mine: { select: { id: true, name: true } } },
      },
    },
    orderBy: { user: { fullName: 'asc' } },
  });
}
/**
 * Получает полную карточку сотрудника.
 *
 * Механизмы:
 * - Загружает учётную запись и активные системные роли.
 * - Загружает историю кадровых назначений.
 * - Для каждого назначения получает должность, БПО, статус,
 *   руководителя и менеджера.
 * - Проверяет право доступа через employees.access.ts.
 *
 * Удалённые записи не скрываются автоматически:
 * доступ определяется правилами canViewEmployee.
 */
export async function getEmployee(actor: User, userId: number) {
  const employee = await prisma.employee.findUnique({
    where: { userId },
    include: {
      user: {
        select: {
          id: true,
          fullName: true,
          login: true,
          isActive: true,
          isDeleted: true,
          systemRoles: {
            where: {
              revokedAt: null,
              systemRole: { isActive: true },
            },
            include: { systemRole: true },
          },
        },
      },
      assignments: {
        orderBy: { startsAt: 'desc' },
        include: {
          position: true,
          base: true,
          status: true,
          supervisor: {
            include: { user: { select: { fullName: true } } },
          },
          manager: {
            include: { user: { select: { fullName: true } } },
          },
        },
      },
    },
  });

  if (!employee) {
    throw notFound('Карточка сотрудника не найдена');
  }

  if (!(await canViewEmployee(actor, employee))) {
    throw forbidden();
  }

  return employee;
}


/**
 * Обновляет основные контактные данные сотрудника.
 *
 * Механизмы:
 * - Проверяет существование сотрудника и учётной записи.
 * - Проверяет право доступа.
 * - Изменяет ФИО, телефон и электронную почту.
 * - Записывает аудит с фиксацией изменений.
 *
 * Изменение выполняется в транзакции.
 */
export async function updateEmployeeProfile(
  actor: User,
  employeeId: number,
  input: EmployeeProfileInput,
) {
  return prisma.$transaction(async (tx) => {
    const employee = await tx.employee.findUnique({
      where: { id: employeeId },
      include: {
        user: {
          include: { systemRoles: { where: { revokedAt: null, systemRole: { isActive: true } }, include: { systemRole: { select: { code: true } } } } },
        },
        assignments: {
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

    const roles = await roleCodes(tx, actor.id);
    const isAdmin = isAdministrator(actor, roles);
    if (employee.user.id === actor.id) throw forbidden();
    if (!isAdmin && employee.user.systemRoles.some((grant) => grant.systemRole.code === 'ADMIN')) throw forbidden();
    await assertCanEditEmployee(actor, employeeId, tx);

    const previous = {
      fullName: employee.user.fullName,
      phone: employee.user.phone,
      email: employee.user.email,
    };

    const updated = await tx.user.update({
      where: { id: employee.userId },
      data: {
        fullName: input.fullName,
        phone: input.phone ?? null,
        email: input.email ?? null,
      },
    });

    await audit(tx, {
      actorId: actor.id,
      action: 'organization.employee.profile.update',
      entityType: 'User',
      entityId: updated.id,
      targetUserId: updated.id,
      diff: diffOf(previous, updated, ['fullName', 'phone', 'email']),
    });

    return {
      id: updated.id,
      fullName: updated.fullName,
      phone: updated.phone,
      email: updated.email,
    };
  });
}

/**
 * Гарантирует наличие карточки Employee и действующего начального назначения для пользователя; синхронизирует системную роль с должностью.
 */
export async function ensureEmployeeAndLegacyRole(
  tx: Tx,
  user: User,
  actorId?: number,
  actorIsAdministrator = false,
) {
  const employee =
    (await tx.employee.findUnique({ where: { userId: user.id } })) ??
    (await tx.employee.create({ data: { userId: user.id } }));

  const activeAssignment = await tx.employeeAssignment.findUnique({ where: { activeEmployeeId: employee.id } });
  if (!activeAssignment) {
    const activeStatus = await tx.assignmentStatus.findUnique({ where: { code: 'ACTIVE' } });
    if (!activeStatus?.isActive) throw conflict('Не настроен активный статус назначения');
    await tx.employeeAssignment.create({
      data: {
        employeeId: employee.id,
        positionId: user.positionId,
        statusId: activeStatus.id,
        track: 'UNASSIGNED',
        startsAt: dateOnly(today()),
        activeEmployeeId: employee.id,
        operationId: randomUUID(),
        createdById: actorId ?? null,
        reason: 'Создано вместе с учётной записью; оргструктура требует назначения',
      },
    });
  }

  if (user.positionId !== null) {
    const position = await tx.position.findUnique({ where: { id: user.positionId }, include: { systemRole: { select: { code: true } } } });
    if (!position) throw badRequest('Должность пользователя не найдена');
    if (position.systemRole.code === 'ADMIN') {
      if (!actorIsAdministrator) throw forbidden();
      const current = await tx.userSystemRole.findFirst({ where: { userId: user.id, systemRoleId: position.systemRoleId, revokedAt: null } });
      if (!current) await tx.userSystemRole.create({ data: { userId: user.id, systemRoleId: position.systemRoleId, currentUserRoleKey: `${user.id}:${position.systemRoleId}`, assignedById: actorId ?? null } });
    } else {
      await syncPositionSystemRole(tx, user.id, position.systemRoleId, actorId ?? user.id);
    }
  }
  return employee;
}

/**
 * Обновляет должность сотрудника и связанную системную роль. Если назначение уже действовало ранее, закрывает его и создаёт новую историческую запись; изменение вносит в журнал.
 */
export async function updateEmployeePosition(tx: Tx, user: User, positionId: number | null, actorId: number) {
  const actorAdminGrant = actorId === undefined
    ? null
    : await tx.userSystemRole.findFirst({ where: { userId: actorId, systemRole: { code: 'ADMIN', isActive: true }, revokedAt: null }, select: { id: true } });
  const employee = await ensureEmployeeAndLegacyRole(tx, user, actorId, !!actorAdminGrant);
  const existing = await currentAssignment(tx, employee.id);
  if (!existing) throw conflict('У сотрудника нет действующего назначения');
  const nextPosition = positionId === null ? null : await tx.position.findUnique({ where: { id: positionId }, include: { systemRole: true } });
  if (!nextPosition?.systemRole.isActive) throw badRequest('Должность должна быть связана с активной системной ролью');
  await syncPositionSystemRole(tx, user.id, nextPosition.systemRoleId, actorId);
  if (existing.positionId === positionId) return;

  const operationId = randomUUID();
  if (existing.startsAt.toISOString().slice(0, 10) === today()) {
    await tx.employeeAssignment.update({ where: { id: existing.id }, data: { positionId } });
  } else {
    const closedStatus = await tx.assignmentStatus.findUnique({ where: { code: 'CLOSED' } });
    const activeStatus = await tx.assignmentStatus.findUnique({ where: { code: 'ACTIVE' } });
    if (!closedStatus || !activeStatus?.isActive) throw conflict('Не настроены статусы назначения');
    await tx.employeeAssignment.update({
      where: { id: existing.id },
      data: { endsAt: previousDay(today()), activeEmployeeId: null, statusId: closedStatus.id },
    });
    await tx.employeeAssignment.create({
      data: {
        employeeId: employee.id,
        positionId,
        baseId: existing.baseId,
        supervisorEmployeeId: existing.supervisorEmployeeId,
        statusId: activeStatus.id,
        track: existing.track,
        startsAt: dateOnly(today()),
        managerId: existing.managerId,
        activeEmployeeId: employee.id,
        reason: 'Изменение должности через совместимый API пользователей',
        operationId,
        createdById: actorId,
      },
    });
  }
  await tx.organizationChange.create({
    data: {
      employeeId: employee.id,
      actorId,
      action: 'employee.position.update',
      previous: { positionId: existing.positionId },
      next: { positionId },
      reason: 'Изменение должности через совместимый API пользователей',
      operationId,
    },
  });
}