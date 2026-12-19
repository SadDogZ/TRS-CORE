
/**
 * Модуль: Employees / Assignments
 *
 * Назначение:
 * Получение текущего кадрового назначения сотрудника.
 *
 * Основной механизм:
 * Ищет назначение по activeEmployeeId.
 * Если активного назначения нет, возвращает null.
 */

import { Prisma, type PrismaClient, type User } from '@prisma/client';
import { prisma, type Tx } from '../../../../core/db.js';
import { badRequest, conflict, forbidden, notFound } from '../../../../core/errors.js';
import { isAdministrator, roleCodes } from '../../shared/access/roles.js';
import type { SYSTEM_ROLE_CODES } from '@app/shared';
import { syncPositionSystemRole } from '../../positionRoles.js';
import { randomUUID } from 'crypto';
import { EXPECTED_SUPERVISOR } from '../../shared/constants.js';
import { audit } from '../../../../core/audit.js';
import type { AssignmentInput } from '../../schemas.js';
import { dateOnly, previousDay, today } from '../../shared/dates/date-utils.js';
import { notifyUsers } from '../../shared/notifications/notifications.service.js';
import type { Database } from '../../shared/types.js';


export async function currentAssignment(
  tx: Database,
  employeeId: number,
) {
  return tx.employeeAssignment.findUnique({
    where: { activeEmployeeId: employeeId },
  });
};
export async function assignEmployeeInTransaction(tx: Tx, actor: User, employeeId: number, input: AssignmentInput) {
      const employee = await tx.employee.findUnique({
        where: { id: employeeId },
        include: { user: { select: { id: true, fullName: true, isActive: true, isDeleted: true } } },
      });
      if (!employee || !employee.user.isActive || employee.user.isDeleted) throw notFound('Сотрудник не найден или заблокирован');

      const roles = await roleCodes(tx, actor.id);
      const administrator = isAdministrator(actor, roles);
      const actorEmployee = await tx.employee.findUnique({ where: { userId: actor.id } });
      const actorAssignment = actorEmployee ? await currentAssignment(tx, actorEmployee.id) : null;
      const actorBaseId = actorAssignment?.baseId ?? null;
      if (!administrator && (!roles.includes('MANAGER') || !actorBaseId)) throw forbidden();

      const existing = await currentAssignment(tx, employeeId);
      const currentEmployeeRoles = await roleCodes(tx, employee.user.id);
      const requestedBaseId = input.baseId ?? existing?.baseId ?? null;
      if (!administrator && requestedBaseId !== actorBaseId) throw forbidden();
      const effectiveBaseId = administrator && input.baseId !== undefined ? input.baseId : existing?.baseId ?? input.baseId ?? null;
      const effectivePositionId = input.positionId === undefined ? existing?.positionId ?? null : input.positionId;
      const position = effectivePositionId === null ? null : await tx.position.findUnique({ where: { id: effectivePositionId }, include: { systemRole: true } });
      if (!position || !position.systemRole.isActive) throw badRequest('Нет должности или сотрудник заблокирован!');
      const expectedRole = position.systemRole.code as (typeof SYSTEM_ROLE_CODES)[number];
      const shopRoles = ['SENIOR_MECHANIC', 'MECHANIC', 'SHOP_FOREMAN', 'SHOP_EMPLOYEE'];
      const fieldRoles = ['MANAGER', 'COORDINATOR', 'EMPLOYEE'];
      if ((input.track === 'TRS' && !fieldRoles.includes(expectedRole)) || (input.track === 'R_AND_M' && !shopRoles.includes(expectedRole))) throw badRequest('Не верно указана роль или роль для типа сотрудника Полевой / Цеховый!');
      await syncPositionSystemRole(tx, employee.user.id, position.systemRoleId, actor.id);
      const isSeniorMechanic = expectedRole === 'SENIOR_MECHANIC';
      if (!effectiveBaseId && !isSeniorMechanic) throw badRequest('Для назначения требуется база: сначала назначьте базу сотруднику');
      if (input.startsAt > today()) throw badRequest('Будущие переводы пока не поддерживаются');
      if (!administrator && effectiveBaseId !== actorAssignment?.baseId) throw forbidden();

      if (effectiveBaseId !== null) {
        const base = await tx.base.findUnique({ where: { id: effectiveBaseId } });
        if (!base?.isActive) throw badRequest('База не найдена или архивирована');
      }
      if (input.positionId) {
        const position = await tx.position.findUnique({ where: { id: input.positionId } });
        if (!position || position.isArchived) throw badRequest('Должность не найдена или архивирована');
      }

      let supervisorUserId: number | null = null;
      if (expectedRole === 'SENIOR_MECHANIC' || expectedRole === 'MANAGER') {
        if (input.supervisorEmployeeId) throw badRequest('Для старшей должности непосредственный руководитель не требуется');
      } else {
        const requiredRole = EXPECTED_SUPERVISOR[expectedRole];
        if (!input.supervisorEmployeeId || !requiredRole) throw badRequest('Укажите непосредственного руководителя');
        if (input.supervisorEmployeeId === employeeId) throw badRequest('Сотрудник не может руководить сам собой');
        const supervisor = await tx.employee.findUnique({
          where: { id: input.supervisorEmployeeId },
          include: { user: { select: { id: true, isActive: true, isDeleted: true } } },
        });
        const supervisorAssignment = supervisor ? await currentAssignment(tx, supervisor.id) : null;
        const supervisorRoles = supervisor ? await roleCodes(tx, supervisor.user.id) : [];
        if (
          !supervisor ||
          !supervisor.user.isActive ||
          supervisor.user.isDeleted ||
          !supervisorAssignment ||
          supervisorAssignment.track !== input.track ||
          (!supervisorRoles.includes(requiredRole) && !(expectedRole === 'COORDINATOR' && supervisorRoles.includes('MANAGER')))
        ) {
          throw badRequest('Непосредственный руководитель не соответствует оргструктуре');
        }
        if (input.track === 'TRS' && supervisorAssignment.baseId !== effectiveBaseId) {
          throw badRequest('Руководитель должен быть назначен на ту же базу');
        }
        if (input.track === 'R_AND_M') {
          if (requiredRole === 'SENIOR_MECHANIC') {
            if (supervisorAssignment.baseId !== null) throw badRequest('Старший механик должен иметь межбазовое назначение');
          } else if (supervisorAssignment.baseId !== effectiveBaseId) {
            throw badRequest('Руководитель должен быть назначен на ту же базу');
          }
        }

        const visited = new Set<number>();
        let cursor: number | null = supervisor.id;
        while (cursor !== null && !visited.has(cursor)) {
          if (cursor === employeeId) throw badRequest('Назначение создаёт цикл подчинения');
          visited.add(cursor);
          const parent = await currentAssignment(tx, cursor);
          cursor = parent?.supervisorEmployeeId ?? null;
        }
        if (cursor !== null) throw conflict('Обнаружен существующий цикл подчинения');
        supervisorUserId = supervisor.user.id;
      }

      let managerEmployeeId = input.managerId ?? existing?.managerId ?? null;
      if (!managerEmployeeId && roles.includes('MANAGER') && actorEmployee) managerEmployeeId = actorEmployee.id;
      if (managerEmployeeId) {
        const managerEmployee = await tx.employee.findUnique({
          where: { id: managerEmployeeId },
          include: { user: { select: { id: true, isActive: true, isDeleted: true } } },
        });
        const managerAssignment = managerEmployee ? await currentAssignment(tx, managerEmployee.id) : null;
        const managerRoles = managerEmployee ? await roleCodes(tx, managerEmployee.user.id) : [];
        if (!managerEmployee || !managerEmployee.user.isActive || managerEmployee.user.isDeleted || !managerAssignment || !managerRoles.includes('MANAGER')) {
          throw badRequest('Ответственный менеджер должен иметь действующую роль MANAGER');
        }
        if (effectiveBaseId !== null && managerAssignment.baseId !== effectiveBaseId) {
          throw badRequest('Ответственный менеджер должен быть назначен на ту же базу');
        }
      }

      const existingStart = existing?.startsAt.toISOString().slice(0, 10);
      const replacingUnassignedPlaceholder = existing?.track === 'UNASSIGNED' && input.startsAt === existingStart;
      if (existing && input.startsAt < existingStart!) {
        throw badRequest('Дата нового назначения должна быть позже текущего');
      }
      if (existing && input.startsAt === existingStart && !replacingUnassignedPlaceholder) {
        throw badRequest('Дата нового назначения должна быть позже текущего');
      }
      if (!administrator && existing?.baseId && existing.baseId !== actorAssignment?.baseId) throw forbidden();

      if (existing && existing.baseId !== effectiveBaseId && currentEmployeeRoles.includes('COORDINATOR')) {
        const assignedMines = await tx.mineCoordinatorAssignment.findMany({
          where: { coordinatorId: employeeId, currentMineId: { not: null } },
          include: { mine: { select: { baseId: true } } },
        });
        if (assignedMines.some((assignment) => assignment.mine.baseId !== effectiveBaseId)) {
          throw conflict('Сначала вручную переназначьте месторождения координатора');
        }
      }

      const activeStatus = await tx.assignmentStatus.findUnique({ where: { code: 'ACTIVE' } });
      const transferStatus = await tx.assignmentStatus.findUnique({ where: { code: 'TRANSFERRED' } });
      if (!activeStatus?.isActive || !transferStatus) throw conflict('Не настроены статусы назначения');
      const operationId = randomUUID();
      if (existing && !replacingUnassignedPlaceholder) {
        await tx.employeeAssignment.update({
          where: { id: existing.id },
          data: {
            endsAt: previousDay(input.startsAt),
            activeEmployeeId: null,
            statusId: transferStatus.id,
          },
        });
      }
      const nextData = {
          employeeId,
          positionId: input.positionId === undefined ? existing?.positionId ?? null : input.positionId,
          baseId: effectiveBaseId,
          supervisorEmployeeId: input.supervisorEmployeeId ?? null,
          managerId: managerEmployeeId,
          statusId: activeStatus.id,
          track: input.track,
          startsAt: dateOnly(input.startsAt),
          activeEmployeeId: employeeId,
          reason: input.reason ?? null,
          operationId,
          createdById: actor.id,
        };
      const next = replacingUnassignedPlaceholder
        ? await tx.employeeAssignment.update({
            where: { id: existing.id },
            data: nextData,
            include: { position: true, base: true, status: true },
          })
        : await tx.employeeAssignment.create({
            data: nextData,
            include: { position: true, base: true, status: true },
          });
      const previousValue = existing
        ? {
            positionId: existing.positionId,
            baseId: existing.baseId,
            supervisorEmployeeId: existing.supervisorEmployeeId,
            managerId: existing.managerId,
            track: existing.track,
          }
        : null;
      const isTransfer = !!existing && !replacingUnassignedPlaceholder;
      const nextValue = {
        positionId: next.positionId,
        baseId: next.baseId,
        supervisorEmployeeId: next.supervisorEmployeeId,
        managerId: next.managerId,
        track: next.track,
      };
      await tx.organizationChange.create({
        data: {
          employeeId,
          actorId: actor.id,
          action: isTransfer ? 'employee.transfer' : 'employee.assign',
          previous: previousValue ?? Prisma.JsonNull,
          next: nextValue,
          reason: input.reason ?? null,
          operationId,
        },
      });
      await audit(tx, {
        actorId: actor.id,
        action: isTransfer ? 'organization.employee.transfer' : 'organization.employee.assign',
        entityType: 'EmployeeAssignment',
        entityId: next.id,
        targetUserId: employee.user.id,
        diff: {
          previous: { from: previousValue, to: null },
          next: { from: null, to: nextValue },
          reason: { from: null, to: input.reason ?? null },
        },
      });
      const recipients: number[] = [employee.user.id];
      if (existing?.supervisorEmployeeId) {
        const oldSupervisor = await tx.employee.findUnique({ where: { id: existing.supervisorEmployeeId }, select: { userId: true } });
        if (oldSupervisor) recipients.push(oldSupervisor.userId);
      }
      if (supervisorUserId) recipients.push(supervisorUserId);
      const changedBaseIds = [existing?.baseId, next.baseId].filter((id): id is number => id !== null && id !== undefined);
      if (changedBaseIds.length) {
        const baseManagers = await tx.employeeAssignment.findMany({
          where: {
            activeEmployeeId: { not: null },
            baseId: { in: changedBaseIds },
            employee: {
              user: {
                systemRoles: {
                  some: {
                    revokedAt: null,
                    systemRole: { code: 'MANAGER', isActive: true },
                  },
                },
              },
            },
          },
          select: { employee: { select: { userId: true } } },
        });
        recipients.push(...baseManagers.map(({ employee: baseManager }) => baseManager.userId));
      }
      await notifyUsers(
        tx,
        recipients,
        operationId,
        'Изменение назначения',
        `Для сотрудника ${employee.user.fullName} создано новое назначение${input.reason ? `: ${input.reason}` : '.'}`,
      );
      return { ...next, operationId };
}
export async function assignEmployee(actor: User, employeeId: number, input: AssignmentInput) {
  try {
    return await prisma.$transaction((tx) => assignEmployeeInTransaction(tx, actor, employeeId, input), {
      isolationLevel: Prisma.TransactionIsolationLevel.Serializable,
    });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Назначение изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}


