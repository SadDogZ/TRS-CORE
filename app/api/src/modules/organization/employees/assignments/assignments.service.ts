
/**
 * Модуль: Employees / Assignments
 *
 * Назначение:
 * Выполняет первичное кадровое назначение сотрудника или его перевод.
 *
 * Основные механизмы:
 * - Проверка полномочий инициатора и доступности сотрудника.
 * - Определение должности, системной роли, БПО и типа персонала.
 * - Проверка структуры подчинения и ответственного менеджера.
 * - Контроль дат и ограничений при переводе между БПО.
 * - Закрытие предыдущего назначения и создание нового.
 * - Запись истории изменений, аудита и уведомлений.
 *
 * Важно:
 * Функция выполняется внутри уже открытой транзакции Tx.
 * Все изменения кадровых данных, истории, аудита и уведомлений
 * фиксируются атомарно: при ошибке транзакция откатывается.
 */
import { Prisma, type User } from '@prisma/client';
import { prisma, type Tx } from '../../../../core/db.js';
import { badRequest, conflict, forbidden, notFound } from '../../../../core/errors.js';
import { isAdministrator, roleCodes } from '../../shared/access/roles.js';
import type { SYSTEM_ROLE_CODES } from '@app/shared';
import { syncPositionSystemRole } from '../roles/position-roles.service.js';
import { randomUUID } from 'crypto';
import { EXPECTED_SUPERVISOR } from '../../shared/constants.js';
import { audit } from '../../../../core/audit.js';
import type { AssignmentInput } from './assignments.schemas.js';
import { dateOnly, previousDay, today } from '../../shared/utils/date-utils.js';
import { notifyUsers } from '../../shared/notifications/notifications.service.js';
import type { Database } from '../../shared/types.js';
import { assertManageableEmployee } from '../employees.access.js';
import { actorBase } from '../../shared/access/base-access.js';


export async function currentAssignment(
  tx: Database,
  employeeId: number,
) {
  return tx.employeeAssignment.findUnique({
    where: { activeEmployeeId: employeeId },
  });
};

export async function assignEmployeeInTransaction(tx: Tx, actor: User, employeeId: number, input: AssignmentInput) {

  // 1. Проверка сотрудника.
  // Назначение разрешено только существующему сотруднику
  // с активной и неудалённой учётной записью.
  const employee = await tx.employee.findUnique({
    where: { id: employeeId },
    include: { user: { select: { id: true, fullName: true, isActive: true, isDeleted: true } } },
  });
  if (!employee || !employee.user.isActive || employee.user.isDeleted) throw notFound('Сотрудник не найден или заблокирован');

  // 2. Проверка полномочий инициатора.
  // Определяем системные роли инициатора, его кадровое назначение и БПО.
  // Администратор не ограничен конкретным БПО.
  // Менеджер может выполнять операции только при наличии действующего назначения на БПО.
  const roles = await roleCodes(tx, actor.id);
  const administrator = isAdministrator(actor, roles);
  const actorEmployee = await tx.employee.findUnique({ where: { userId: actor.id } });
  const actorAssignment = actorEmployee ? await currentAssignment(tx, actorEmployee.id) : null;
  const actorBaseId = actorAssignment?.baseId ?? null;
  if (!administrator && (!roles.includes('MANAGER') || !actorBaseId)) throw forbidden();

  // 3. Определение исходного и нового назначения.
  // Получаем текущее назначение сотрудника и его действующие роли.
  // Если БПО или должность не переданы, используем текущие значения.
  // Для администратора явно переданный baseId имеет приоритет.
  const existing = await currentAssignment(tx, employeeId);
  const currentEmployeeRoles = await roleCodes(tx, employee.user.id);
  const requestedBaseId = input.baseId ?? existing?.baseId ?? null;
  if (!administrator && requestedBaseId !== actorBaseId) throw forbidden();
  const effectiveBaseId = administrator && input.baseId !== undefined ? input.baseId : existing?.baseId ?? input.baseId ?? null;
  const effectivePositionId = input.positionId === undefined ? existing?.positionId ?? null : input.positionId;

  if (!administrator && employeeId === actorEmployee?.id) throw forbidden();
  if (!administrator && currentEmployeeRoles.includes('ADMIN')) throw forbidden();
  // 4. Проверка должности и системной роли.
  // Должность должна существовать и иметь активную системную роль.
  // По системной роли определяется допустимость назначения
  // на полевой или цеховой трек.
  const position = effectivePositionId === null ? null : await tx.position.findUnique({ where: { id: effectivePositionId }, include: { systemRole: true } });
  if (!position || !position.systemRole.isActive) throw badRequest('Нет должности или сотрудник заблокирован!');
  const expectedRole = position.systemRole.code as (typeof SYSTEM_ROLE_CODES)[number];
  const roleRank: Record<string, number> = { ADMIN: 4, MANAGER: 3, COORDINATOR: 2, SENIOR_MECHANIC: 2, MECHANIC: 1, SHOP_FOREMAN: 1, SHOP_EMPLOYEE: 1, EMPLOYEE: 1 };
  if (!administrator && (expectedRole === 'ADMIN' || roleRank[expectedRole] >= roleRank.MANAGER)) throw forbidden();
  const shopRoles = ['SENIOR_MECHANIC', 'MECHANIC', 'SHOP_FOREMAN', 'SHOP_EMPLOYEE'];
  const fieldRoles = ['MANAGER', 'COORDINATOR', 'EMPLOYEE'];
  if ((input.track === 'TRS' && !fieldRoles.includes(expectedRole)) || (input.track === 'R_AND_M' && !shopRoles.includes(expectedRole))) throw badRequest('Не верно указана роль или роль для типа сотрудника Полевой / Цеховый!');

  // Синхронизация системной роли с должностью.
  // Сервис отзывает прежние кадровые роли и назначает роль выбранной должности.
  // Независимая административная роль ADMIN сохраняется.
  await syncPositionSystemRole(tx, employee.user.id, position.systemRoleId, actor.id);

  // 5. Проверка БПО и даты начала назначения.
  // Старший механик может иметь межбазовое назначение.
  // Для остальных сотрудников БПО обязательно.
  // Будущие переводы пока не поддерживаются.
  const isSeniorMechanic = expectedRole === 'SENIOR_MECHANIC';
  if (!effectiveBaseId && !isSeniorMechanic) throw badRequest('Для назначения требуется база: сначала назначьте базу сотруднику');
  if (input.startsAt > today()) throw badRequest('Будущие переводы пока не поддерживаются');
  if (!administrator && effectiveBaseId !== actorAssignment?.baseId) throw forbidden();

  // Проверка существования и активности выбранного БПО.
  if (effectiveBaseId !== null) {
    const base = await tx.base.findUnique({ where: { id: effectiveBaseId } });
    if (!base?.isActive) throw badRequest('База не найдена или архивирована');
  }

  // Дополнительная проверка должности на отсутствие архивации.
  if (input.positionId) {
    const position = await tx.position.findUnique({ where: { id: input.positionId } });
    if (!position || position.isArchived) throw badRequest('Должность не найдена или архивирована');
  }

  // 6. Проверка непосредственного руководителя.
  // Для MANAGER и SENIOR_MECHANIC непосредственный руководитель не требуется.
  // Для остальных должностей руководитель обязателен и должен соответствовать
  // установленной иерархии EXPECTED_SUPERVISOR.
  let supervisorUserId: number | null = null;
  if (expectedRole === 'SENIOR_MECHANIC' || expectedRole === 'MANAGER') {
    if (input.supervisorEmployeeId) throw badRequest('Для старшей должности непосредственный руководитель не требуется');
  } else {
    const requiredRole = EXPECTED_SUPERVISOR[expectedRole];
    if (!input.supervisorEmployeeId || !requiredRole) throw badRequest('Укажите непосредственного руководителя');
    if (input.supervisorEmployeeId === employeeId) throw badRequest('Сотрудник не может руководить сам собой');

    // Проверяем существование, активность и действующее назначение руководителя.
    const supervisor = await tx.employee.findUnique({
      where: { id: input.supervisorEmployeeId },
      include: { user: { select: { id: true, isActive: true, isDeleted: true } } },
    });
    const supervisorAssignment = supervisor ? await currentAssignment(tx, supervisor.id) : null;
    const supervisorRoles = supervisor ? await roleCodes(tx, supervisor.user.id) : [];

    // Сверяем роль руководителя с требуемой ролью.
    // Для координатора дополнительно допускается руководитель с ролью MANAGER.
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

    // Для полевого персонала руководитель должен относиться к тому же БПО.
    if (input.track === 'TRS' && supervisorAssignment.baseId !== effectiveBaseId) {
      throw badRequest('Руководитель должен быть назначен на ту же базу');
    }

    // Для цехового персонала старший механик должен иметь межбазовое назначение.
    // Остальные руководители должны относиться к тому же БПО.
    if (input.track === 'R_AND_M') {
      if (requiredRole === 'SENIOR_MECHANIC') {
        if (supervisorAssignment.baseId !== null) throw badRequest('Старший механик должен иметь межбазовое назначение');
      } else if (supervisorAssignment.baseId !== effectiveBaseId) {
        throw badRequest('Руководитель должен быть назначен на ту же базу');
      }
    }

    // Проверка циклического подчинения.
    // Поднимаемся по цепочке руководителей и проверяем,
    // не приведёт ли новое назначение к замкнутой иерархии.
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

  // 7. Определение ответственного менеджера.
  // Используем переданный managerId или сохраняем прежнего менеджера.
  // Если менеджер не указан, а операцию выполняет менеджер БПО,
  // назначаем его ответственным автоматически.
  let managerEmployeeId = input.managerId ?? existing?.managerId ?? null;
  if (!managerEmployeeId && roles.includes('MANAGER') && actorEmployee) managerEmployeeId = actorEmployee.id;

  // Проверяем активность менеджера, его действующее назначение,
  // наличие системной роли MANAGER и соответствие БПО.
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

  // 8. Проверка хронологии кадровых назначений.
  // Новое назначение должно начинаться позже текущего.
  // Исключение: техническое назначение UNASSIGNED можно заменить
  // с сохранением той же даты начала.
  const existingStart = existing?.startsAt.toISOString().slice(0, 10);
  const replacingUnassignedPlaceholder = existing?.track === 'UNASSIGNED' && input.startsAt === existingStart;
  if (existing && input.startsAt < existingStart!) {
    throw badRequest('Дата нового назначения должна быть позже текущего');
  }
  if (existing && input.startsAt === existingStart && !replacingUnassignedPlaceholder) {
    throw badRequest('Дата нового назначения должна быть позже текущего');
  }

  // Менеджер не может переводить сотрудника, текущее назначение которого
  // относится к другому БПО.
  if (!administrator && existing?.baseId && existing.baseId !== actorAssignment?.baseId) throw forbidden();

  // 9. Дополнительная проверка перевода координатора.
  // Перед сменой БПО проверяем закреплённые за координатором месторождения.
  // Перевод запрещён, пока месторождения другого БПО не переназначены.
  if (existing && existing.baseId !== effectiveBaseId && currentEmployeeRoles.includes('COORDINATOR')) {
    const assignedMines = await tx.mineCoordinatorAssignment.findMany({
      where: { coordinatorId: employeeId, currentMineId: { not: null } },
      include: { mine: { select: { baseId: true } } },
    });
    if (assignedMines.some((assignment) => assignment.mine.baseId !== effectiveBaseId)) {
      throw conflict('Сначала вручную переназначьте месторождения координатора');
    }
  }

  // 10. Получение справочных статусов.
  // Для нового назначения необходим активный статус ACTIVE.
  // При переводе предыдущее назначение получает статус TRANSFERRED.
  const activeStatus = await tx.assignmentStatus.findUnique({ where: { code: 'ACTIVE' } });
  const transferStatus = await tx.assignmentStatus.findUnique({ where: { code: 'TRANSFERRED' } });
  if (!activeStatus?.isActive || !transferStatus) throw conflict('Не настроены статусы назначения');

  // Идентификатор связывает кадровое изменение, аудит и уведомления
  // в рамках одной операции.
  const operationId = randomUUID();

  // 11. Закрытие предыдущего назначения.
  // Предыдущее назначение заканчивается за день до начала нового.
  // activeEmployeeId освобождается, статус меняется на TRANSFERRED.
  // Техническое назначение UNASSIGNED не закрываем:
  // оно будет обновлено новой кадровой информацией ниже.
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

  // 12. Формирование данных нового назначения.
  // Сохраняем сотрудника, должность, БПО, руководителя, менеджера,
  // тип персонала, дату начала, основание и инициатора операции.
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

  // При замене UNASSIGNED обновляем существующую запись.
  // В остальных случаях создаём новую запись назначения.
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

  // 13. Подготовка данных для истории изменений.
  // previousValue — состояние до операции.
  // nextValue — состояние после операции.
  // При первичном назначении предыдущие значения отсутствуют.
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

  // 14. Запись организационной истории.
  // Разделяем первичное назначение employee.assign
  // и перевод employee.transfer.
  // operationId позволяет связать связанные записи операции.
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

  // 15. Запись аудита.
  // Фиксируем инициатора, объект изменения, сотрудника,
  // предыдущие и новые значения, а также основание операции.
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

  // 16. Формирование списка получателей уведомлений.
  // Уведомляем сотрудника, прежнего руководителя и нового руководителя.
  // Дополнительно находим менеджеров БПО, затронутых переводом.
  const recipients: number[] = [employee.user.id];
  if (existing?.supervisorEmployeeId) {
    const oldSupervisor = await tx.employee.findUnique({ where: { id: existing.supervisorEmployeeId }, select: { userId: true } });
    if (oldSupervisor) recipients.push(oldSupervisor.userId);
  }
  if (supervisorUserId) recipients.push(supervisorUserId);

  // Учитываем как прежнее, так и новое БПО сотрудника.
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

  // 17. Создание уведомлений.
  // notifyUsers удаляет дубликаты получателей и использует operationId
  // для защиты от повторного создания одинаковых уведомлений.
  // Уведомления сохраняются в той же транзакции, что и назначение.
  await notifyUsers(
    tx,
    recipients,
    operationId,
    'Изменение назначения',
    `Для сотрудника ${employee.user.fullName} создано новое назначение${input.reason ? `: ${input.reason}` : '.'}`,
  );

  // Возвращаем созданное или обновлённое назначение
  // вместе с идентификатором всей операции.
  return { ...next, operationId };
}


/**
 * Создаёт кадровое назначение в транзакции.
 *
 * Основные механизмы:
 * - Уровень изоляции Serializable.
 * - Обработка конфликтов параллельного изменения.
 * - Преобразование ошибок Prisma P2002 и P2034
 *   в понятную ошибку для пользователя.
 */
export async function assignEmployee(
  actor: User,
  employeeId: number,
  input: AssignmentInput,
) {
  try {
    return await prisma.$transaction(
      (tx) => assignEmployeeInTransaction(tx, actor, employeeId, input),
      {
        isolationLevel: Prisma.TransactionIsolationLevel.Serializable,
      },
    );
  } catch (error) {
    if (
      error instanceof Prisma.PrismaClientKnownRequestError &&
      ['P2002', 'P2034'].includes(error.code)
    ) {
      throw conflict(
        'Назначение изменилось параллельно; обновите данные и повторите операцию',
      );
    }

    throw error;
  }
}

/** Записывает ответственного менеджера в действующее назначение, не создавая перевод. */
export async function setEmployeeManager(actor: User, employeeId: number, managerId: number) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  await assertManageableEmployee(actor, employeeId);
  return prisma.$transaction(async (tx) => {
    const existing = await currentAssignment(tx, employeeId);
    if (!existing) throw conflict('У сотрудника нет действующего назначения');
    if (!isAdministrator(actor, roles)) {
      const scope = await actorBase(tx, actor);
      if (!scope || existing.baseId !== scope) throw forbidden();
    }
    if (managerId === employeeId) throw badRequest('Сотрудник не может быть ответственным менеджером сам для себя');
    const managerEmployee = await tx.employee.findUnique({
      where: { id: managerId },
      include: { user: { select: { id: true, isActive: true, isDeleted: true } } },
    });
    const managerAssignment = managerEmployee ? await currentAssignment(tx, managerEmployee.id) : null;
    const managerRoles = managerEmployee ? await roleCodes(tx, managerEmployee.user.id) : [];
    if (!managerEmployee || !managerEmployee.user.isActive || managerEmployee.user.isDeleted || !managerAssignment || !managerRoles.includes('MANAGER')) {
      throw badRequest('Ответственный менеджер должен иметь действующую роль MANAGER');
    }
    if (existing.baseId !== null && managerAssignment.baseId !== existing.baseId) {
      throw badRequest('Ответственный менеджер должен быть назначен на ту же базу');
    }
    if (existing.managerId === managerId) return existing;
    const updated = await tx.employeeAssignment.update({
      where: { id: existing.id },
      data: { managerId },
      include: { manager: { include: { user: { select: { fullName: true } } } } },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.employee.manager',
      entityType: 'EmployeeAssignment',
      entityId: existing.id,
      diff: { managerId: { from: existing.managerId, to: managerId } },
    });
    return updated;
  });
}
