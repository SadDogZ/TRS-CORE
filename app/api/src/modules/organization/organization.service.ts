import { randomUUID } from 'node:crypto';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { Prisma, type PrismaClient, type User } from '@prisma/client';
import { PHOTO_MAX_BYTES, PHOTO_TYPES, todayInTimezone, SYSTEM_ROLE_DIRECTORY, SYSTEM_ROLE_CODES } from '@app/shared';
import type { Tx } from '../../core/db.js';
import { prisma } from '../../core/db.js';
import { config } from '../../core/config.js';
import { badRequest, conflict, forbidden, notFound } from '../../core/errors.js';
import { audit, diffOf } from '../../core/audit.js';
import { syncPositionSystemRole } from './positionRoles.js';
import type {
  AccountRolesInput,
  AddendumInput,
  AssignmentInput,
  BaseInput,
  BaseUpdateInput,
  BulkWellContractBasisInput,
  ContractInput,
  ContractUpdateInput,
  ContractPermissionInput,
  CustomerObjectCoordinatorAssignmentInput,
  CustomerObjectInput,
  CustomerInput,
  CustomerRepresentativeInput,
  CustomerUpdateInput,
  EmployeeProfileInput,
  MineCoordinatorInput,
  MineInput,
  PadInput,
  PadUpdateInput,
  StatusCatalogInput,
  StatusCatalogUpdateInput,
  WellInput,
  WellContractBasisInput,
  WorkAuthorizationInput,
  WorkExecutionInput,
  WorkTypeInput,
  WorkTypeUpdateInput,
} from './schemas.js';

const EXCLUSIVE_ORG_ROLES = [
  'MANAGER',
  'COORDINATOR',
  'SENIOR_MECHANIC',
  'MECHANIC',
  'SHOP_FOREMAN',
  'SHOP_EMPLOYEE',
] as const;

const INITIAL_BASES = [
  { name: 'Нижневартовск', code: 'NZV_BPO' },
  { name: 'Астрахань', code: 'ASTR_BPO' },
  { name: 'Усинск', code: 'USI_BPO' },
  { name: 'Новый Уренгой', code: 'NUR_BPO' },
  { name: 'Южно-Сахалинск', code: 'YSH_BPO' },
] as const;

/** Должности рабочей области TRS/R&M. Имена совпадают с демо-сидом; системная роль задаёт права доступа. */
const INITIAL_POSITIONS = [
  ['Менеджер БПО', 'MANAGER'],
  ['Координатор проекта', 'COORDINATOR'],
  ['Техник по бурению, категория 1', 'EMPLOYEE'],
  ['Техник по бурению, категория 2', 'EMPLOYEE'],
  ['Техник по бурению, категория 3', 'EMPLOYEE'],
  ['Инженер по бурению, категория 1', 'EMPLOYEE'],
  ['Инженер по бурению, категория 2', 'EMPLOYEE'],
  ['Инженер по бурению, категория 3', 'EMPLOYEE'],
  ['Инженер по бурению, без категории', 'EMPLOYEE'],
  ['Руководитель группы', 'EMPLOYEE'],
  ['Старший инженер по бурению', 'EMPLOYEE'],
  ['Старший механик', 'SENIOR_MECHANIC'],
  ['Механик', 'MECHANIC'],
  ['Мастер цеха', 'SHOP_FOREMAN'],
  ['Слесарь, категория 1', 'SHOP_EMPLOYEE'],
  ['Слесарь, категория 2', 'SHOP_EMPLOYEE'],
  ['Слесарь, категория 3', 'SHOP_EMPLOYEE'],
] as const;

const INITIAL_WORK_TYPES = [
  { code: 'CASING_RUN', name: 'Спуск ОК' },
  { code: 'LINER_RUN', name: 'Спуск хвостовика' },
  { code: 'COMPLETION', name: 'Заканчивание' },
] as const;

const ASSIGNMENT_STATUSES = [
  ['ACTIVE', 'Действующее', 1],
  ['CLOSED', 'Закрыто', 2],
  ['TRANSFERRED', 'Переведено', 3],
] as const;

const WORKFLOW_STATUSES = {
  contract: [
    ['DRAFT', 'Черновик', false, 1],
    ['ACTIVE', 'Действует', true, 2],
    ['CLOSED', 'Закрыт', false, 3],
    ['ARCHIVED', 'В архиве', false, 4],
  ],
  addendum: [
    ['DRAFT', 'Черновик', false, 1],
    ['ACTIVE', 'Действует', true, 2],
    ['CLOSED', 'Закрыто', false, 3],
  ],
  work: [
    ['PLANNED', 'Запланирована', 1],
    ['IN_PROGRESS', 'Выполняется', 2],
    ['COMPLETED', 'Завершена', 3],
    ['CANCELLED', 'Отменена', 4],
  ],
} as const;

/**
 * Возвращает текущую календарную дату в часовом поясе Europe/Moscow.
 */
const today = () => todayInTimezone('Europe/Moscow');
/**
 * Преобразует строку даты YYYY-MM-DD в объект Date без привязки времени к локальному часовому поясу.
 */
const dateOnly = (value: string) => new Date(`${value}T00:00:00.000Z`);
/**
 * Нормализует текст для сравнения: заменяет null/undefined пустой строкой, удаляет пробелы по краям и приводит к нижнему регистру.
 */
const normalize = (value: string | null | undefined) => (value ?? '').trim().toLowerCase();
/**
 * Формирует ключ уникальности представителя заказчика из ФИО, телефона, электронной почты и типа связи.
 */
const representativeDedupKey = (input: CustomerRepresentativeInput) =>
  `${normalize(input.fullName)}|${normalize(input.phone)}|${normalize(input.email)}|${normalize(input.relationship)}`;

/**
 * Определяет список БПО, данные которых доступны пользователю: администратору — все активные базы, менеджеру — его база, координатору — базы закреплённых объектов заказчика.
 */
async function customerScopeBaseIds(tx: Database, actor: User, roles: string[]) {
  if (isAdministrator(actor, roles)) {
    const bases = await tx.base.findMany({ where: { isActive: true }, select: { id: true } });
    return bases.map((item) => item.id);
  }
  if (roles.includes('MANAGER')) {
    const baseId = await actorBase(tx, actor);
    return baseId ? [baseId] : [];
  }
  if (roles.includes('COORDINATOR')) {
    const employee = await tx.employee.findUnique({ where: { userId: actor.id }, select: { id: true } });
    if (!employee) return [];
    const assignments = await tx.customerObjectCoordinatorAssignment.findMany({
      where: { coordinatorId: employee.id, currentCustomerObjectId: { not: null } },
      select: { customerObject: { select: { baseId: true } } },
    });
    return [...new Set(assignments.map((item) => item.customerObject.baseId))];
  }
  return [];
}

/**
 * Инициализирует системные справочники TRS: роли, статусы назначений, договоров, допсоглашений и работ, базы, должности и типы работ. Использует upsert, поэтому повторный запуск не создаёт дубликаты.
 */
export async function initializeOrganizationCatalog() {
  await Promise.all([
    ...SYSTEM_ROLE_CODES.map((code) => {
      const definition = SYSTEM_ROLE_DIRECTORY[code];
      return prisma.systemRole.upsert({ where: { code }, update: { ...definition }, create: { code, ...definition } });
    }),
    ...ASSIGNMENT_STATUSES.map(([code, name, sortOrder]) =>
      prisma.assignmentStatus.upsert({ where: { code }, update: {}, create: { code, name, sortOrder } }),
    ),
    ...WORKFLOW_STATUSES.contract.map(([code, name, allowsWork, sortOrder]) =>
      prisma.contractStatus.upsert({ where: { code }, update: {}, create: { code, name, allowsWork, sortOrder } }),
    ),
    ...WORKFLOW_STATUSES.addendum.map(([code, name, allowsWork, sortOrder]) =>
      prisma.addendumStatus.upsert({ where: { code }, update: {}, create: { code, name, allowsWork, sortOrder } }),
    ),
    ...WORKFLOW_STATUSES.work.map(([code, name, sortOrder]) =>
      prisma.workStatus.upsert({ where: { code }, update: {}, create: { code, name, sortOrder } }),
    ),
    ...INITIAL_BASES.map(({ name, code }) =>
      prisma.base.upsert({ where: { code }, update: { name, isActive: true }, create: { name, code } }),
    ),
    ...INITIAL_POSITIONS.map(([name, roleCode], sortOrder) => prisma.position.upsert({
      where: { name },
      update: { systemRole: { connect: { code: roleCode } }, isArchived: false, sortOrder: sortOrder + 1 },
      create: { name, sortOrder: sortOrder + 1, systemRole: { connect: { code: roleCode } } },
    })),
    ...INITIAL_WORK_TYPES.map(({ code, name }) =>
      prisma.workType.upsert({ where: { code }, update: {}, create: { code, name, requiresContractPermission: true } }),
    ),
  ]);
}

/**
 * Гарантирует наличие карточки Employee и действующего начального назначения для пользователя; синхронизирует системную роль с должностью.
 */
export async function ensureEmployeeAndLegacyRole(tx: Tx, user: User, actorId?: number) {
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
  const employee = await ensureEmployeeAndLegacyRole(tx, user, actorId);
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

type Database = Tx | PrismaClient;

/**
 * Возвращает коды активных системных ролей пользователя; дополнительно учитывает правило, по которому MANAGER получает полномочия COORDINATOR.
 */
async function roleCodes(tx: Database, userId: number) {
  const grants = await tx.userSystemRole.findMany({
    where: { userId, revokedAt: null, systemRole: { isActive: true } },
    select: { systemRole: { select: { code: true } } },
  });
  const codes = grants.map((grant) => grant.systemRole.code);
  if (codes.includes('MANAGER') && !codes.includes('COORDINATOR')) codes.push('COORDINATOR');
  return codes;
}

/**
 * Проверяет, назначена ли пользователю указанная системная роль.
 */
async function hasSystemRole(tx: Tx, userId: number, code: string) {
  return (await roleCodes(tx, userId)).includes(code);
}

/**
 * Проверяет наличие у пользователя роли ADMIN.
 */
function isAdministrator(actor: User, roles: string[]) {
  return roles.includes('ADMIN');
}

/**
 * Определяет БПО, к которому пользователь привязан через своё текущее кадровое назначение; если назначения нет, возвращает null.
 */
async function actorBase(tx: Database, actor: User) {
  const employee = await tx.employee.findUnique({ where: { userId: actor.id } });
  if (!employee) return null;
  const assignment = await tx.employeeAssignment.findUnique({ where: { activeEmployeeId: employee.id } });
  return assignment?.baseId ?? null;
}

/**
 * Проверяет доступ пользователя к указанному БПО: администратор имеет общий доступ, менеджер — только к своей базе; иначе выбрасывает ошибку доступа.
 */
async function assertBaseAccess(tx: Database, actor: User, baseId: number, actorRoles?: string[]) {
  const roles = actorRoles ?? (await roleCodes(tx, actor.id));
  if (isAdministrator(actor, roles)) return;
  if (!roles.includes('MANAGER') || (await actorBase(tx, actor)) !== baseId) throw forbidden();
}

/**
 * Определяет, может ли пользователь просматривать карточку сотрудника: администратор, сам сотрудник, менеджер своей базы или координатор своего подчинённого.
 */
export async function canViewEmployee(actor: User, employee: { id: number; assignments?: { baseId: number | null; supervisorEmployeeId: number | null; activeEmployeeId: number | null }[] }) {
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) return true;
  const actorEmployee = await prisma.employee.findUnique({ where: { userId: actor.id }, select: { id: true } });
  if (actorEmployee?.id === employee.id) return true;
  const active = employee.assignments?.find((assignment) => assignment.activeEmployeeId !== null);
  const scope = await actorBase(prisma, actor);
  if (roles.includes('MANAGER') && scope !== null && active?.baseId === scope) return true;
  if (roles.includes('COORDINATOR')) {
    if (actorEmployee && active?.supervisorEmployeeId === actorEmployee.id) return true;
  }
  return false;
}

/** Проверяет, что actor вправе просматривать/редактировать карточку сотрудника employeeId, и возвращает employee с userId. */
export async function assertManageableEmployee(actor: User, employeeId: number) {
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: {
      user: { select: { isDeleted: true } },
      assignments: { where: { activeEmployeeId: { not: null } }, select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true } },
    },
  });
  if (!employee || employee.user.isDeleted) throw notFound('Сотрудник не найден');
  if (!(await canViewEmployee(actor, employee))) throw forbidden();
  return employee;
}

/** Проверяет, что actor вправе создавать персонал на указанной базе (ADMIN — везде, MANAGER — только своя база). */
export async function assertEmployeeBaseAssignable(actor: User, baseId: number | null | undefined) {
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) return;
  if (!roles.includes('MANAGER')) throw forbidden();
  if (!baseId || (await actorBase(prisma, actor)) !== baseId) throw forbidden();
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
 * Возвращает список сотрудников, доступных по роли и организационной области пользователя, вместе с основными кадровыми и организационными данными.
 */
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
 * Возвращает месторождения, доступные пользователю, с данными БПО, количеством кустов/скважин и текущими назначениями координаторов.
 */
export async function listMines(actor: User, baseId?: number) {
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) {
    return prisma.mine.findMany({
      where: { ...(baseId && { baseId }) },
      include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } },
      orderBy: [{ baseId: 'asc' }, { name: 'asc' }],
    });
  }
  const employee = await prisma.employee.findUnique({ where: { userId: actor.id } });
  if (roles.includes('MANAGER')) {
    const scope = await actorBase(prisma, actor);
    if (!scope || (baseId !== undefined && baseId !== scope)) throw forbidden();
    return prisma.mine.findMany({ where: { baseId: scope }, include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } }, orderBy: { name: 'asc' } });
  }
  if (roles.includes('COORDINATOR') && employee) {
    return prisma.mine.findMany({
      where: {
        coordinatorAssignments: { some: { coordinatorId: employee.id, currentMineId: { not: null } } },
        ...(baseId && { baseId }),
      },
      include: { base: true, _count: { select: { pads: true, wells: true } }, coordinatorAssignments: { where: { currentMineId: { not: null } }, include: { coordinator: { include: { user: { select: { fullName: true } } } } } } },
      orderBy: { name: 'asc' },
    });
  }
  throw forbidden();
}

/**
 * Загружает месторождение и проверяет его активность и право пользователя на просмотр; возвращает найденное месторождение либо выбрасывает ошибку.
 */
async function assertMineReadable(actor: User, mineId: number) {
  const mine = await prisma.mine.findUnique({ where: { id: mineId }, include: { base: true } });
  if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
  const roles = await roleCodes(prisma, actor.id);
  if (isAdministrator(actor, roles)) return mine;
  const employee = await prisma.employee.findUnique({ where: { userId: actor.id } });
  const current = employee ? await currentAssignment(prisma, employee.id) : null;
  const manager = roles.includes('MANAGER') && current?.baseId === mine.baseId;
  const coordinator =
    roles.includes('COORDINATOR') &&
    !!employee &&
    !!(await prisma.mineCoordinatorAssignment.findFirst({
      where: { mineId, coordinatorId: employee.id, currentMineId: mineId },
    }));
  if (!manager && !coordinator) throw forbidden();
  return mine;
}

/**
 * Возвращает скважины выбранного месторождения с действующими договорными основаниями; предварительно проверяет доступ к месторождению.
 */
export async function listWells(actor: User, mineId: number) {
  await assertMineReadable(actor, mineId);
  return prisma.well.findMany({
    where: { mineId },
    include: { contractBases: { where: { currentWellId: { not: null } }, include: { contract: true, addendum: true } } },
    orderBy: { name: 'asc' },
  });
}

/**
 * Возвращает работы заказчика, связанные со скважиной, предварительно проверяя активность скважины, месторождения, БПО и доступ пользователя.
 */
export async function listCustomerSiteWorksForWell(actor: User, wellId: number) {
  const well = await prisma.well.findUnique({
    where: { id: wellId },
    include: { mine: { select: { baseId: true, isActive: true, base: { select: { isActive: true } } } } },
  });
  if (!well?.isActive || !well.mine.isActive || !well.mine.base.isActive) throw notFound('Скважина не найдена или архивирована');
  await assertBaseAccess(prisma, actor, well.mine.baseId);
  const works = await prisma.customerSiteWork.findMany({
    where: { wellId },
    include: { customer: { select: { id: true, name: true } } },
    orderBy: [{ startsAt: 'desc' }, { id: 'desc' }],
  });
  return works.map((work) => ({
    id: work.id,
    name: work.name,
    customer: work.customer,
    startsAt: work.startsAt.toISOString().slice(0, 10),
    expectedEndAt: work.expectedEndAt.toISOString().slice(0, 10),
  }));
}

/** Договоры рабочей области: администратор видит все базы, менеджер — свою, остальные — пустой список. */
export async function listWorkspaceContracts(actor: User, includeArchived = false) {
  const roles = await roleCodes(prisma, actor.id);
  const baseId = isAdministrator(actor, roles) ? null : roles.includes('MANAGER') ? await actorBase(prisma, actor) : -1;
  return prisma.contract.findMany({
    where: {
      ...(baseId === null ? {} : { baseId: baseId ?? -1 }),
      ...(includeArchived ? {} : { status: { code: { not: 'ARCHIVED' } } }),
    },
    include: { customer: true, base: true, status: true, addenda: { include: { status: true } } },
    orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
  });
}

/**
 * Возвращает договоры указанного БПО с заказчиком, статусом и допсоглашениями; проверяет доступ к БПО и по умолчанию исключает архивные записи.
 */
export async function listContracts(actor: User, baseId: number, includeArchived = false) {
  await assertBaseAccess(prisma, actor, baseId);
  return prisma.contract.findMany({
    where: { baseId, ...(includeArchived ? {} : { status: { code: { not: 'ARCHIVED' } } }) },
    include: { customer: true, base: true, status: true, addenda: { include: { status: true } } },
    orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
  });
}

/** Архивирует договор: переводит его в статус ARCHIVED, не удаляя записи. Предупреждает о незавершённых работах, но не блокирует операцию. */
export async function archiveContract(actor: User, contractId: number) {
  return prisma.$transaction(async (tx) => {
    const existing = await tx.contract.findUnique({ where: { id: contractId }, include: { status: true } });
    if (!existing) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    if (existing.status.code === 'ARCHIVED') return existing;
    const archivedStatus = await tx.contractStatus.findUnique({ where: { code: 'ARCHIVED' } });
    if (!archivedStatus) throw conflict('Статус ARCHIVED не настроен в справочнике статусов договора');
    const openWork = await tx.workExecution.count({ where: { contractId, status: { code: { in: ['PLANNED', 'IN_PROGRESS'] } } } });
    const updated = await tx.contract.update({ where: { id: contractId }, data: { statusId: archivedStatus.id }, include: { customer: true, base: true, status: true } });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.archive',
      entityType: 'Contract',
      entityId: contractId,
      diff: { status: { from: existing.status.code, to: 'ARCHIVED' } },
    });
    return { ...updated, hadOpenWork: openWork > 0 };
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Возвращает заказчиков, связанных с доступными пользователю БПО, договорами или объектами заказчика.
 */
export async function listCustomers(actor: User) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  return prisma.customer.findMany({
    where: {
      isActive: true,
      ...(isAdministrator(actor, roles)
        ? {}
        : {
            OR: [
              { baseId: { in: baseIds } },
              { contracts: { some: { baseId: { in: baseIds } } } },
              { objects: { some: { baseId: { in: baseIds }, isActive: true } } },
            ],
          }),
    },
    orderBy: { name: 'asc' },
  });
}

/**
 * Формирует справочник заказчиков с учётом области доступа и необязательного поискового запроса.
 */
export async function listCustomerDirectory(actor: User, search?: string) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  const term = search?.trim();
  const items = await prisma.customer.findMany({
    where: {
      ...(term
        ? {
            OR: [
              { name: { contains: term } },
              { code: { contains: term } },
              { address: { contains: term } },
            ],
          }
        : {}),
      ...(isAdministrator(actor, roles)
        ? {}
        : {
            OR: [
              { baseId: { in: baseIds } },
              { contracts: { some: { baseId: { in: baseIds } } } },
              { objects: { some: { baseId: { in: baseIds } } } },
            ],
          }),
    },
    include: {
      contracts: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        select: { id: true },
      },
      objects: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        select: { id: true },
      },
    },
    orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
  });
  return items.map((item) => ({
    id: item.id,
    name: item.name,
    code: item.code,
    address: item.address,
    comments: item.comments,
    status: item.isActive ? 'ACTIVE' : 'INACTIVE',
    objectsCount: item.objects.length,
    contractsCount: item.contracts.length,
  }));
}

/**
 * Возвращает подробную карточку заказчика: представителей, договоры, объекты и закреплённых координаторов; ограничивает данные областью доступа пользователя.
 */
export async function getCustomerDetails(actor: User, customerId: number) {
  const roles = await roleCodes(prisma, actor.id);
  const baseIds = await customerScopeBaseIds(prisma, actor, roles);
  if (!baseIds.length && !isAdministrator(actor, roles)) throw forbidden();
  const customer = await prisma.customer.findUnique({
    where: { id: customerId },
    include: {
      representatives: { orderBy: [{ fullName: 'asc' }, { id: 'asc' }] },
      contracts: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        include: { status: true, base: { select: { id: true, name: true } } },
        orderBy: [{ startsAt: 'desc' }, { number: 'asc' }],
      },
      objects: {
        where: isAdministrator(actor, roles) ? {} : { baseId: { in: baseIds } },
        include: {
          base: { select: { id: true, name: true } },
          contract: { select: { id: true, number: true } },
          coordinatorAssignments: {
            where: { currentCustomerObjectId: { not: null } },
            include: { coordinator: { include: { user: { select: { fullName: true } } } } },
          },
        },
        orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
      },
    },
  });
  if (!customer) throw notFound('Заказчик не найден');
  if (!isAdministrator(actor, roles)) {
    const visible = customer.baseId && baseIds.includes(customer.baseId)
      || customer.contracts.length > 0
      || customer.objects.length > 0;
    if (!visible) throw forbidden();
  }
  return customer;
}

/**
 * Возвращает полный список заказчиков для административного интерфейса с сортировкой по активности и названию.
 */
export async function listAdminCustomers() {
  return prisma.customer.findMany({ orderBy: [{ isActive: 'desc' }, { name: 'asc' }] });
}

/**
 * Изменяет данные заказчика. Проверяет роль и доступ к заказчику, выполняет обновление в транзакции и записывает изменения в аудит.
 */
export async function updateCustomer(actor: User, customerId: number, input: CustomerUpdateInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.customer.findUnique({ where: { id: customerId } });
    if (!existing) throw notFound('Заказчик не найден');
    if (!isAdministrator(actor, roles)) {
      const scopeBase = await actorBase(tx, actor);
      const inScope = scopeBase !== null && (
        existing.baseId === scopeBase
        || await tx.contract.count({ where: { customerId, baseId: scopeBase } }) > 0
        || await tx.customerObject.count({ where: { customerId, baseId: scopeBase } }) > 0
      );
      if (!inScope) throw forbidden();
    }
    const updated = await tx.customer.update({ where: { id: customerId }, data: input });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.update',
      entityType: 'Customer',
      entityId: customerId,
      diff: diffOf(existing, updated, ['name', 'code', 'address', 'comments', 'isActive']),
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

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

/**
 * Создаёт объект заказчика и связывает его с БПО и, при наличии, договором. Проверяет соответствие договора базе и записывает событие аудита.
 */
export async function createCustomerObject(actor: User, customerId: number, input: CustomerObjectInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const customer = await tx.customer.findUnique({ where: { id: customerId }, select: { id: true, baseId: true } });
    if (!customer) throw notFound('Заказчик не найден');
    const managerBase = roles.includes('MANAGER') ? await actorBase(tx, actor) : null;
    if (roles.includes('MANAGER') && !managerBase) throw forbidden();
    const baseId = managerBase ?? customer.baseId;
    if (!baseId) throw badRequest('Сначала назначьте заказчику базу через менеджера или укажите договор своей базы');
    const contract = input.contractId
      ? await tx.contract.findUnique({ where: { id: input.contractId }, select: { id: true, baseId: true } })
      : null;
    if (input.contractId && (!contract || contract.baseId !== baseId)) {
      throw badRequest('Договор должен относиться к базе объекта заказчика');
    }
    const created = await tx.customerObject.create({
      data: {
        customerId,
        baseId,
        contractId: input.contractId ?? null,
        name: input.name,
        relationship: input.relationship,
        comments: input.comments ?? null,
        status: input.status,
        isActive: input.isActive ?? true,
      },
      include: { base: { select: { id: true, name: true } }, contract: { select: { id: true, number: true } } },
    });
    if (customer.baseId === null) {
      await tx.customer.update({ where: { id: customerId }, data: { baseId } });
    }
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.object.create',
      entityType: 'CustomerObject',
      entityId: created.id,
    });
    return created;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Обновляет объект заказчика, его договорную привязку, статус и комментарии; проверяет доступ к БПО и корректность договора.
 */
export async function updateCustomerObject(actor: User, customerId: number, objectId: number, input: CustomerObjectInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.customerObject.findFirst({ where: { id: objectId, customerId } });
    if (!existing) throw notFound('Объект заказчика не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    const contract = input.contractId
      ? await tx.contract.findUnique({ where: { id: input.contractId }, select: { id: true, baseId: true } })
      : null;
    if (input.contractId && (!contract || contract.baseId !== existing.baseId)) {
      throw badRequest('Договор должен относиться к базе объекта заказчика');
    }
    const updated = await tx.customerObject.update({
      where: { id: objectId },
      data: {
        contractId: input.contractId ?? null,
        name: input.name,
        relationship: input.relationship,
        comments: input.comments ?? null,
        status: input.status,
        isActive: input.isActive ?? true,
      },
      include: {
        base: { select: { id: true, name: true } },
        contract: { select: { id: true, number: true } },
        coordinatorAssignments: {
          where: { currentCustomerObjectId: { not: null } },
          include: { coordinator: { include: { user: { select: { fullName: true } } } } },
        },
      },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.object.update',
      entityType: 'CustomerObject',
      entityId: objectId,
      diff: diffOf(existing, updated, ['name', 'contractId', 'relationship', 'comments', 'status', 'isActive']),
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Назначает координатора на объект заказчика с ведением истории периодов. Проверяет активность объекта, роль координатора, его БПО и дату назначения.
 */
export async function assignCustomerObjectCoordinator(actor: User, objectId: number, input: CustomerObjectCoordinatorAssignmentInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  try {
    return await prisma.$transaction(async (tx) => {
      const customerObject = await tx.customerObject.findUnique({ where: { id: objectId } });
      if (!customerObject || !customerObject.isActive) throw notFound('Объект заказчика не найден или архивирован');
      await assertBaseAccess(tx, actor, customerObject.baseId);
      const coordinator = await tx.employee.findUnique({
        where: { id: input.coordinatorEmployeeId },
        include: { user: { select: { isActive: true, isDeleted: true } } },
      });
      const assignment = coordinator ? await currentAssignment(tx, coordinator.id) : null;
      if (
        !coordinator
        || !coordinator.user.isActive
        || coordinator.user.isDeleted
        || !assignment
        || assignment.baseId !== customerObject.baseId
        || assignment.track !== 'TRS'
        || !(await hasSystemRole(tx, coordinator.userId, 'COORDINATOR'))
      ) {
        throw badRequest('Координатор должен иметь действующее назначение TRS на базу объекта заказчика');
      }
      if (input.startsAt > today()) throw badRequest('Будущие назначения пока не поддерживаются');
      const existing = await tx.customerObjectCoordinatorAssignment.findUnique({ where: { currentCustomerObjectId: objectId } });
      if (existing && input.startsAt <= existing.startsAt.toISOString().slice(0, 10)) {
        throw badRequest('Дата нового назначения должна быть позже текущего');
      }
      if (existing?.coordinatorId === coordinator.id) throw conflict('Этот координатор уже закреплён за объектом');
      const operationId = randomUUID();
      if (existing) {
        await tx.customerObjectCoordinatorAssignment.update({
          where: { id: existing.id },
          data: { endsAt: previousDay(input.startsAt), currentCustomerObjectId: null },
        });
      }
      const created = await tx.customerObjectCoordinatorAssignment.create({
        data: {
          customerObjectId: objectId,
          coordinatorId: coordinator.id,
          startsAt: dateOnly(input.startsAt),
          currentCustomerObjectId: objectId,
          operationId,
          comment: input.comment ?? null,
          createdById: actor.id,
        },
        include: {
          coordinator: { include: { user: { select: { fullName: true } } } },
          customerObject: { select: { id: true, name: true } },
        },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.customer.object.coordinator.assign',
        entityType: 'CustomerObjectCoordinatorAssignment',
        entityId: created.id,
      });
      return created;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Назначение координатора объекта изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Возвращает активные типы работ пользователям с разрешёнными ролями ADMIN, MANAGER или COORDINATOR.
 */
export async function listWorkTypes(actor: User) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER') && !roles.includes('COORDINATOR')) throw forbidden();
  return prisma.workType.findMany({ where: { isActive: true }, orderBy: { name: 'asc' } });
}

/**
 * Возвращает полный справочник типов работ для административного управления, включая неактивные записи.
 */
export async function listAdminWorkTypes() {
  return prisma.workType.findMany({ orderBy: [{ isActive: 'desc' }, { name: 'asc' }] });
}

/**
 * Изменяет параметры типа работ. Доступно только администратору; изменение сохраняется транзакционно и попадает в аудит.
 */
export async function updateWorkType(actor: User, workTypeId: number, input: WorkTypeUpdateInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const existing = await tx.workType.findUnique({ where: { id: workTypeId } });
    if (!existing) throw notFound('Вид работ не найден');
    const updated = await tx.workType.update({ where: { id: workTypeId }, data: input });
    await audit(tx, { actorId: actor.id, action: 'organization.workType.update', entityType: 'WorkType', entityId: workTypeId, diff: diffOf(existing, updated, ['name', 'requiresContractPermission', 'isActive']) });
    return updated;
  });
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

/**
 * Создаёт месторождение в указанном активном БПО после проверки доступа пользователя; записывает событие аудита.
 */
export async function createMine(actor: User, baseId: number, input: MineInput) {
  return prisma.$transaction(async (tx) => {
    await assertBaseAccess(tx, actor, baseId);
    const base = await tx.base.findUnique({ where: { id: baseId } });
    if (!base?.isActive) throw notFound('База не найдена или архивирована');
    const mine = await tx.mine.create({
      data: { baseId, name: input.name, createdById: actor.id },
    });
    await audit(tx, { actorId: actor.id, action: 'mine.create', entityType: 'Mine', entityId: mine.id });
    return mine;
  });
}

/**
 * Создаёт скважину в месторождении. При переданном номере куста находит или создаёт соответствующий куст и связывает со скважиной.
 */
export async function createWell(actor: User, mineId: number, input: WellInput) {
  return prisma.$transaction(async (tx) => {
    const mine = await tx.mine.findUnique({ where: { id: mineId } });
    if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
    await assertBaseAccess(tx, actor, mine.baseId);
    const clusterNumber = input.clusterNumber?.trim() || null;
    const pad = clusterNumber
      ? await tx.wellPad.upsert({
          where: { mineId_name: { mineId, name: clusterNumber } },
          update: { isActive: true },
          create: { mineId, name: clusterNumber, createdById: actor.id },
        })
      : null;
    const well = await tx.well.create({
      data: { mineId, padId: pad?.id ?? null, name: input.name, code: input.code ?? null, clusterNumber, createdById: actor.id },
    });
    await audit(tx, { actorId: actor.id, action: 'well.create', entityType: 'Well', entityId: well.id });
    return well;
  });
}

/**
 * Возвращает кусты выбранного месторождения после проверки доступа к нему.
 */
export async function listPads(actor: User, mineId: number) {
  await assertMineReadable(actor, mineId);
  return prisma.wellPad.findMany({
    where: { mineId },
    include: { _count: { select: { wells: true } } },
    orderBy: [{ isActive: 'desc' }, { name: 'asc' }],
  });
}

/**
 * Создаёт куст в указанном месторождении; проверяет доступ и отсутствие недопустимой привязки.
 */
export async function createPad(actor: User, mineId: number, input: PadInput) {
  return prisma.$transaction(async (tx) => {
    const mine = await tx.mine.findUnique({ where: { id: mineId } });
    if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
    await assertBaseAccess(tx, actor, mine.baseId);
    const name = input.name.trim();
    const duplicate = await tx.wellPad.findUnique({ where: { mineId_name: { mineId, name } } });
    if (duplicate) throw conflict('Куст с таким названием уже есть на месторождении');
    const pad = await tx.wellPad.create({ data: { mineId, name, createdById: actor.id } });
    await audit(tx, { actorId: actor.id, action: 'organization.pad.create', entityType: 'WellPad', entityId: pad.id });
    return pad;
  });
}

/**
 * Изменяет данные куста в пределах указанного месторождения; проверяет существование записи и права доступа.
 */
export async function updatePad(actor: User, mineId: number, padId: number, input: PadUpdateInput) {
  return prisma.$transaction(async (tx) => {
    const pad = await tx.wellPad.findUnique({ where: { id: padId } });
    if (!pad || pad.mineId !== mineId) throw notFound('Куст не найден');
    const mine = await tx.mine.findUnique({ where: { id: mineId } });
    if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
    await assertBaseAccess(tx, actor, mine.baseId);
    const name = input.name?.trim();
    if (name && name !== pad.name) {
      const duplicate = await tx.wellPad.findUnique({ where: { mineId_name: { mineId, name } } });
      if (duplicate) throw conflict('Куст с таким названием уже есть на месторождении');
    }
    const updated = await tx.wellPad.update({
      where: { id: padId },
      data: {
        ...(name ? { name } : {}),
        ...(input.isActive !== undefined ? { isActive: input.isActive } : {}),
      },
    });
    if (name && name !== pad.name) {
      await tx.well.updateMany({ where: { padId }, data: { clusterNumber: name } });
    }
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.pad.update',
      entityType: 'WellPad',
      entityId: padId,
      diff: diffOf(pad, updated, ['name', 'isActive']),
    });
    return updated;
  });
}

/**
 * Обновляет профильные данные сотрудника после проверки прав на управление его карточкой; фиксирует изменения.
 */
export async function updateEmployeeProfile(actor: User, employeeId: number, input: EmployeeProfileInput) {
  return prisma.$transaction(async (tx) => {
    const employee = await tx.employee.findUnique({
      where: { id: employeeId },
      include: { user: true, assignments: { select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true } } },
    });
    if (!employee || employee.user.isDeleted) throw notFound('Сотрудник не найден');
    if (!(await canViewEmployee(actor, employee))) throw forbidden();
    const previous = {
      fullName: employee.user.fullName,
      phone: employee.user.phone,
      email: employee.user.email,
    };
    const updated = await tx.user.update({
      where: { id: employee.userId },
      data: { fullName: input.fullName, phone: input.phone ?? null, email: input.email ?? null },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.employee.profile.update',
      entityType: 'User',
      entityId: updated.id,
      targetUserId: updated.id,
      diff: diffOf(previous, updated, ['fullName', 'phone', 'email']),
    });
    return { id: updated.id, fullName: updated.fullName, phone: updated.phone, email: updated.email };
  });
}

/**
 * Изменяет набор системных ролей учётной записи с проверкой полномочий и допустимых назначений; сохраняет изменения ролей.
 */
export async function setAccountRoles(actor: User, userId: number, input: AccountRolesInput) {
  const roles = [...new Set(input.roles)];
  if (roles.filter((role) => EXCLUSIVE_ORG_ROLES.includes(role as (typeof EXCLUSIVE_ORG_ROLES)[number])).length > 1) throw badRequest('One employee can have only one organizational management role');
  try {
    return await prisma.$transaction(async (tx) => {
      const target = await tx.user.findFirst({ where: { id: userId, isDeleted: false }, include: { position: { select: { systemRoleId: true } } } });
      if (!target) throw notFound('User not found');
      const positionRole = target.position ? await tx.systemRole.findUnique({ where: { id: target.position.systemRoleId }, select: { code: true, isActive: true } }) : null;
      if (!positionRole?.isActive) throw badRequest('The position must have an active system role');
      if (!roles.includes(positionRole.code as (typeof SYSTEM_ROLE_CODES)[number])) throw badRequest('System role must match the user position');
      const current = await tx.userSystemRole.findMany({ where: { userId, revokedAt: null }, include: { systemRole: { select: { code: true } } } });
      const roleRows = await tx.systemRole.findMany({ where: { code: { in: roles }, isActive: true } });
      if (roleRows.length !== roles.length) throw badRequest('One or more system roles are inactive');
      if (roles.includes('SENIOR_MECHANIC') && await tx.userSystemRole.findUnique({ where: { globalRoleKey: 'SENIOR_MECHANIC' } })) {
        const senior = roleRows.find((role) => role.code === 'SENIOR_MECHANIC')!;
        const existingSenior = await tx.userSystemRole.findUnique({ where: { currentUserRoleKey: String(userId) + ':' + senior.id } });
        if (!existingSenior) throw conflict('A senior mechanic is already assigned');
      }
      const currentCodes = current.map((grant) => grant.systemRole.code);
      const nextCodes = new Set<string>(roles);
      if (currentCodes.includes('ADMIN') && !nextCodes.has('ADMIN')) throw badRequest('Administrator grant cannot be removed through this endpoint');
      const removed = current.filter((grant) => !nextCodes.has(grant.systemRole.code));
      const currentCodeSet = new Set(currentCodes);
      const added = roleRows.filter((role) => !currentCodeSet.has(role.code));
      if (!removed.length && !added.length) return { userId, roles: [...currentCodes].sort() };
      const now = new Date();
      for (const grant of removed) await tx.userSystemRole.update({ where: { id: grant.id }, data: { currentUserRoleKey: null, globalRoleKey: null, revokedAt: now } });
      for (const role of added) await tx.userSystemRole.create({ data: { userId, systemRoleId: role.id, currentUserRoleKey: String(userId) + ':' + role.id, globalRoleKey: role.code === 'SENIOR_MECHANIC' ? 'SENIOR_MECHANIC' : null, assignedById: actor.id } });
      await tx.user.update({ where: { id: userId }, data: { tokenVersion: { increment: 1 } } });
      const employee = await tx.employee.findUnique({ where: { userId } });
      if (employee) await tx.organizationChange.create({ data: { employeeId: employee.id, actorId: actor.id, action: 'system_roles.update', previous: currentCodes, next: roles, operationId: randomUUID() } });
      await audit(tx, { actorId: actor.id, action: 'organization.roles.update', entityType: 'User', entityId: userId, targetUserId: userId, diff: { roles: { from: currentCodes, to: roles } } });
      return { userId, roles: [...roles].sort() };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) throw conflict('System role is already assigned or being updated concurrently');
    throw error;
  }
}

type StatusCategory = StatusCatalogInput['category'];

/**
 * Возвращает элементы справочника статусов для указанной категории.
 */
export async function listStatuses(category: StatusCategory) {
  switch (category) {
    case 'assignment':
      return prisma.assignmentStatus.findMany({ orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }] });
    case 'contract':
      return prisma.contractStatus.findMany({ orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }] });
    case 'addendum':
      return prisma.addendumStatus.findMany({ orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }] });
    case 'work':
      return prisma.workStatus.findMany({ orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }] });
  }
}

/**
 * Создаёт новый статус в выбранном справочнике. Проверяет права администратора и корректность категории/параметров.
 */
export async function createStatus(actor: User, input: StatusCatalogInput) {
  const common = { code: input.code, name: input.name, sortOrder: input.sortOrder ?? 0 };
  return prisma.$transaction(async (tx) => {
    switch (input.category) {
      case 'assignment':
      {
        const result = await tx.assignmentStatus.create({ data: common });
        await audit(tx, {
          actorId: actor.id,
          action: 'organization.status.create',
          entityType: 'assignmentStatus',
          entityId: result.id,
          diff: { code: { from: null, to: input.code }, name: { from: null, to: input.name } },
        });
        return result;
      }
      case 'contract':
      {
        const result = await tx.contractStatus.create({ data: { ...common, allowsWork: input.allowsWork ?? false } });
        await audit(tx, {
          actorId: actor.id,
          action: 'organization.status.create',
          entityType: 'contractStatus',
          entityId: result.id,
          diff: { code: { from: null, to: input.code }, name: { from: null, to: input.name } },
        });
        return result;
      }
      case 'addendum':
      {
        const result = await tx.addendumStatus.create({ data: { ...common, allowsWork: input.allowsWork ?? false } });
        await audit(tx, {
          actorId: actor.id,
          action: 'organization.status.create',
          entityType: 'addendumStatus',
          entityId: result.id,
          diff: { code: { from: null, to: input.code }, name: { from: null, to: input.name } },
        });
        return result;
      }
      case 'work':
      {
        const result = await tx.workStatus.create({ data: common });
        await audit(tx, {
          actorId: actor.id,
          action: 'organization.status.create',
          entityType: 'workStatus',
          entityId: result.id,
          diff: { code: { from: null, to: input.code }, name: { from: null, to: input.name } },
        });
        return result;
      }
    }
  });
}

/**
 * Изменяет статус в выбранной категории справочника, проверяя существование записи и административные полномочия.
 */
export async function updateStatus(actor: User, category: StatusCategory, id: number, input: StatusCatalogUpdateInput) {
  const data = {
    ...(input.name !== undefined && { name: input.name }),
    ...(input.sortOrder !== undefined && { sortOrder: input.sortOrder }),
    ...(input.isActive !== undefined && { isActive: input.isActive }),
  };
  return prisma.$transaction(async (tx) => {
  const recordStatusChange = async (
    before: { name: string; sortOrder: number; isActive: boolean; allowsWork?: boolean },
    after: { name: string; sortOrder: number; isActive: boolean; allowsWork?: boolean },
  ) =>
    audit(tx, {
      actorId: actor.id,
      action: 'organization.status.update',
      entityType: `${category}Status`,
      entityId: id,
      diff: diffOf(before, after, ['name', 'sortOrder', 'isActive', 'allowsWork']),
    });

  switch (category) {
    case 'assignment': {
      const existing = await tx.assignmentStatus.findUnique({ where: { id } });
      if (!existing) throw notFound('Статус назначения не найден');
      if (input.isActive === false && (await tx.employeeAssignment.count({ where: { statusId: id, activeEmployeeId: { not: null } } }))) {
        throw conflict('Нельзя деактивировать статус действующего назначения');
      }
      const updated = await tx.assignmentStatus.update({ where: { id }, data });
      await recordStatusChange(existing, updated);
      return updated;
    }
    case 'contract': {
      const existing = await tx.contractStatus.findUnique({ where: { id } });
      if (!existing) throw notFound('Статус договора не найден');
      const updated = await tx.contractStatus.update({
        where: { id },
        data: { ...data, ...(input.allowsWork !== undefined && { allowsWork: input.allowsWork }) },
      });
      await recordStatusChange(existing, updated);
      return updated;
    }
    case 'addendum': {
      const existing = await tx.addendumStatus.findUnique({ where: { id } });
      if (!existing) throw notFound('Статус дополнительного соглашения не найден');
      const updated = await tx.addendumStatus.update({
        where: { id },
        data: { ...data, ...(input.allowsWork !== undefined && { allowsWork: input.allowsWork }) },
      });
      await recordStatusChange(existing, updated);
      return updated;
    }
    case 'work': {
      const existing = await tx.workStatus.findUnique({ where: { id } });
      if (!existing) throw notFound('Статус выполнения работ не найден');
      const updated = await tx.workStatus.update({ where: { id }, data });
      await recordStatusChange(existing, updated);
      return updated;
    }
  }
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Находит текущее действующее кадровое назначение сотрудника по уникальному признаку activeEmployeeId.
 */
async function currentAssignment(tx: Database, employeeId: number) {
  return tx.employeeAssignment.findUnique({ where: { activeEmployeeId: employeeId } });
}

/**
 * Создаёт уведомления для указанных пользователей о выполненном организационном действии; используется внутренними операциями сервиса.
 */
async function notifyUsers(
  tx: Tx,
  userIds: number[],
  operationId: string,
  title: string,
  body: string,
) {
  for (const userId of [...new Set(userIds)]) {
    await tx.notification.create({
      data: {
        userId,
        kind: 'ORGANIZATION',
        title,
        body,
        dedupKey: `org:${operationId}:${userId}`,
      },
    });
  }
}

/**
 * Возвращает дату, предшествующую указанной; используется для закрытия предыдущего периода назначения.
 */
const previousDay = (value: string) => {
  const date = dateOnly(value);
  date.setUTCDate(date.getUTCDate() - 1);
  return date;
};

const EXPECTED_SUPERVISOR: Record<string, string> = {
  COORDINATOR: 'MANAGER',
  EMPLOYEE: 'COORDINATOR',
  MECHANIC: 'SENIOR_MECHANIC',
  SHOP_FOREMAN: 'MECHANIC',
  SHOP_EMPLOYEE: 'SHOP_FOREMAN',
};

/**
 * Выполняет кадровое назначение или перевод сотрудника внутри уже открытой транзакции: проверяет роли, БПО, должность, руководителя и даты, закрывает прежний период и создаёт новый.
 */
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
      const isManager = expectedRole === 'MANAGER';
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

/**
 * Оборачивает кадровое назначение в транзакцию с уровнем изоляции Serializable; преобразует конфликты параллельного изменения в понятную ошибку.
 */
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

/**
 * Назначает координатора на месторождение с сохранением истории назначений. Проверяет доступ к БПО, роль и соответствие базы координатора.
 */
export async function assignMineCoordinator(actor: User, mineId: number, input: MineCoordinatorInput) {
  try {
    return await prisma.$transaction(async (tx) => {
      const mine = await tx.mine.findUnique({ where: { id: mineId } });
      if (!mine?.isActive) throw notFound('Месторождение не найдено или архивировано');
      await assertBaseAccess(tx, actor, mine.baseId);

      const coordinator = await tx.employee.findUnique({
        where: { id: input.coordinatorEmployeeId },
        include: { user: { select: { id: true, isActive: true, isDeleted: true } } },
      });
      const assignment = coordinator ? await currentAssignment(tx, coordinator.id) : null;
      if (
        !coordinator ||
        !coordinator.user.isActive ||
        coordinator.user.isDeleted ||
        !assignment ||
        assignment.track !== 'TRS' ||
        assignment.baseId !== mine.baseId ||
        !(await hasSystemRole(tx, coordinator.user.id, 'COORDINATOR'))
      ) {
        throw badRequest('Координатор должен иметь действующее назначение TRS на базу месторождения');
      }
      if (input.startsAt > today()) throw badRequest('Будущие переводы пока не поддерживаются');
      const existing = await tx.mineCoordinatorAssignment.findUnique({ where: { currentMineId: mineId } });
      if (existing && input.startsAt <= existing.startsAt.toISOString().slice(0, 10)) {
        throw badRequest('Дата нового назначения должна быть позже текущего');
      }
      if (existing?.coordinatorId === coordinator.id) throw conflict('Этот координатор уже закреплён за месторождением');

      const operationId = randomUUID();
      if (existing) {
        await tx.mineCoordinatorAssignment.update({
          where: { id: existing.id },
          data: { endsAt: previousDay(input.startsAt), currentMineId: null },
        });
      }
      const next = await tx.mineCoordinatorAssignment.create({
        data: {
          mineId,
          coordinatorId: coordinator.id,
          currentMineId: mineId,
          startsAt: dateOnly(input.startsAt),
          operationId,
          createdById: actor.id,
        },
      });
      await tx.organizationChange.create({
        data: {
          employeeId: coordinator.id,
          actorId: actor.id,
          action: 'mine.coordinator.transfer',
          previous: existing ? { coordinatorEmployeeId: existing.coordinatorId } : Prisma.JsonNull,
          next: { mineId, coordinatorEmployeeId: coordinator.id },
          reason: input.reason ?? null,
          operationId,
        },
      });
      const recipients = [coordinator.user.id];
      if (existing) {
        const previousCoordinator = await tx.employee.findUnique({
          where: { id: existing.coordinatorId },
          select: { userId: true },
        });
        if (previousCoordinator) recipients.push(previousCoordinator.userId);
      }
      await notifyUsers(tx, recipients, operationId, 'Назначен координатор месторождения', `Месторождение «${mine.name}» закреплено за вами.`);
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.mine.coordinator',
        entityType: 'MineCoordinatorAssignment',
        entityId: next.id,
        targetUserId: coordinator.user.id,
        diff: {
          coordinatorEmployeeId: { from: existing?.coordinatorId ?? null, to: coordinator.id },
          reason: { from: null, to: input.reason ?? null },
        },
      });
      return { ...next, operationId };
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Назначение координатора изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Проверяет, разрешено ли пользователю выполнить работу по указанной скважине, типу работ, дате и договорному основанию; возвращает результат проверки и причину отказа.
 */
async function checkWorkAuthorization(db: Database, actor: User, input: WorkAuthorizationInput) {
  const performedAt = dateOnly(input.performedAt);
  const well = await db.well.findUnique({
    where: { id: input.wellId },
    include: { mine: { include: { base: true } } },
  });
  if (!well?.isActive || !well.mine.isActive || !well.mine.base.isActive) throw notFound('Скважина не найдена или архивирована');
  const actorRoles = await roleCodes(db, actor.id);
  if (!isAdministrator(actor, actorRoles)) {
    const employee = await db.employee.findUnique({ where: { userId: actor.id } });
    const assignment = employee ? await currentAssignment(db, employee.id) : null;
    const isManager = actorRoles.includes('MANAGER') && assignment?.baseId === well.mine.baseId;
    const isCoordinator =
      actorRoles.includes('COORDINATOR') &&
      !!employee &&
      !!(await db.mineCoordinatorAssignment.findFirst({
        where: { mineId: well.mineId, coordinatorId: employee.id, currentMineId: well.mineId },
      }));
    const isBaseStaff = assignment?.baseId === well.mine.baseId && actorRoles.some((role) => role !== 'ADMIN');
    if (!isManager && !isCoordinator && !isBaseStaff) throw forbidden();
  }

  const workType = await db.workType.findUnique({ where: { id: input.workTypeId } });
  if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
  const bases = await db.wellContractBasis.findMany({
    where: {
      wellId: well.id,
      startsAt: { lte: performedAt },
      OR: [{ endsAt: null }, { endsAt: { gte: performedAt } }],
    },
    include: {
      contract: { include: { status: true } },
      addendum: { include: { contract: { include: { status: true } }, status: true } },
    },
    take: 2,
  });
  if (bases.length !== 1) return { authorized: false as const, reason: 'На дату выполнения не найдено единственное договорное основание' };

  const basis = bases[0];
  const contract = basis.contract ?? basis.addendum?.contract;
  if (!contract || contract.baseId !== well.mine.baseId) {
    return { authorized: false as const, reason: 'Договор не относится к базе скважины' };
  }
  if (
    performedAt < contract.startsAt ||
    performedAt > contract.endsAt ||
    !contract.status.isActive ||
    !contract.status.allowsWork
  ) {
    return { authorized: false as const, reason: 'Основной договор не разрешает работы на указанную дату' };
  }
  if (basis.addendum) {
    if (
      performedAt < basis.addendum.startsAt ||
      performedAt > basis.addendum.endsAt ||
      !basis.addendum.status.isActive ||
      !basis.addendum.status.allowsWork
    ) {
      return { authorized: false as const, reason: 'Дополнительное соглашение не действует на указанную дату' };
    }
  }
  const contractPermission = await db.contractWorkPermission.findUnique({
    where: { contractId_workTypeId: { contractId: contract.id, workTypeId: workType.id } },
  });
  const addendumPermission = basis.addendum
    ? await db.addendumWorkPermission.findUnique({
        where: { addendumId_workTypeId: { addendumId: basis.addendum.id, workTypeId: workType.id } },
      })
    : null;
  const effectivePermission = addendumPermission?.isAllowed ?? contractPermission?.isAllowed;
  if (effectivePermission === false) {
    return { authorized: false as const, reason: 'Вид работ запрещён договором или дополнительным соглашением' };
  }
  if (workType.requiresContractPermission && effectivePermission !== true) {
    return { authorized: false as const, reason: 'Вид работ не разрешён договором' };
  }
  return {
    authorized: true as const,
    contractId: contract.id,
    addendumId: basis.addendum?.id ?? null,
    wellId: well.id,
    workTypeId: workType.id,
    performedAt: input.performedAt,
  };
}

/**
 * Публичная точка проверки допуска к выполнению работы; передаёт входные данные во внутреннюю проверку полномочий и договорных условий.
 */
export async function authorizeWork(actor: User, input: WorkAuthorizationInput) {
  return checkWorkAuthorization(prisma, actor, input);
}

/**
 * Создаёт заказчика с проверкой роли и области БПО; сохраняет запись в транзакции и регистрирует действие.
 */
export async function createCustomer(actor: User, input: CustomerInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles) && !roles.includes('MANAGER')) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const managerBaseId = roles.includes('MANAGER') ? await actorBase(tx, actor) : null;
    if (roles.includes('MANAGER') && !managerBaseId) throw forbidden();
    const customer = await tx.customer.create({
      data: {
        name: input.name,
        code: input.code ?? null,
        address: input.address ?? null,
        comments: input.comments ?? null,
        baseId: managerBaseId,
      },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.customer.create',
      entityType: 'Customer',
      entityId: customer.id,
      diff: {
        name: { from: null, to: customer.name },
        code: { from: null, to: customer.code },
        address: { from: null, to: customer.address },
        comments: { from: null, to: customer.comments },
      },
    });
    return customer;
  });
}

/**
 * Создаёт договор для заказчика и БПО. Проверяет доступ, активность связанных записей и корректность статуса, затем сохраняет договор.
 */
export async function createContract(actor: User, baseId: number, input: ContractInput) {
  return prisma.$transaction(async (tx) => {
    await assertBaseAccess(tx, actor, baseId);
    const [base, customer, status] = await Promise.all([
      tx.base.findUnique({ where: { id: baseId } }),
      tx.customer.findUnique({ where: { id: input.customerId } }),
      tx.contractStatus.findUnique({ where: { id: input.statusId } }),
    ]);
    if (!base?.isActive) throw notFound('База не найдена или архивирована');
    if (!customer?.isActive) throw badRequest('Заказчик не найден или деактивирован');
    if (customer.baseId !== null && customer.baseId !== baseId) throw badRequest('Заказчик закреплён за другой базой');
    if (!status?.isActive) throw badRequest('Статус договора не найден или деактивирован');
    if (status.code === 'ARCHIVED') throw badRequest('Архивация договора выполняется отдельным действием');
    const contract = await tx.contract.create({
      data: {
        baseId,
        customerId: customer.id,
        statusId: status.id,
        number: input.number,
        startsAt: dateOnly(input.startsAt),
        endsAt: dateOnly(input.endsAt),
        createdById: actor.id,
      },
      include: { customer: true, base: true, status: true },
    });
    if (customer.baseId === null) {
      await tx.customer.update({ where: { id: customer.id }, data: { baseId } });
    }
    await audit(tx, { actorId: actor.id, action: 'organization.contract.create', entityType: 'Contract', entityId: contract.id });
    return contract;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Обновляет договор и его связи. Проверяет доступ, корректность заказчика/статуса и ограничения, связанные с уже назначенными скважинами и работами.
 */
export async function updateContract(actor: User, contractId: number, input: ContractUpdateInput) {
  return prisma.$transaction(async (tx) => {
    const existing = await tx.contract.findUnique({ where: { id: contractId }, include: { customer: true, status: true } });
    if (!existing) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, existing.baseId);
    const [customer, status] = await Promise.all([
      tx.customer.findUnique({ where: { id: input.customerId } }),
      tx.contractStatus.findUnique({ where: { id: input.statusId } }),
    ]);
    if (!customer || (!customer.isActive && customer.id !== existing.customerId)) throw badRequest('Заказчик не найден или деактивирован');
    if (!status || (!status.isActive && status.id !== existing.statusId)) throw badRequest('Статус договора не найден или деактивирован');
    if (status.code === 'ARCHIVED' && existing.status.code !== 'ARCHIVED') throw badRequest('Архивация договора выполняется отдельным действием');

    const startsAt = dateOnly(input.startsAt);
    const endsAt = dateOnly(input.endsAt);
    const bases = await tx.wellContractBasis.findMany({
      where: { contractId },
      select: { startsAt: true, endsAt: true },
    });
    if (bases.some((basis) => basis.startsAt < startsAt || (basis.endsAt !== null && basis.endsAt > endsAt))) {
      throw badRequest('Период договора не может исключать существующие договорные основания');
    }
    const outOfRangeAddendum = await tx.contractAddendum.findFirst({
      where: {
        contractId,
        OR: [{ startsAt: { lt: startsAt } }, { endsAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeAddendum) throw badRequest('Период договора должен включать периоды существующих допсоглашений');
    const outOfRangeAddendumBasis = await tx.wellContractBasis.findFirst({
      where: {
        addendum: { contractId },
        OR: [{ startsAt: { lt: startsAt } }, { endsAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeAddendumBasis) throw badRequest('Период договора не может исключать основания по допсоглашениям');
    const outOfRangeExecution = await tx.workExecution.findFirst({
      where: {
        contractId,
        OR: [{ performedAt: { lt: startsAt } }, { performedAt: { gt: endsAt } }],
      },
      select: { id: true },
    });
    if (outOfRangeExecution) throw badRequest('Период договора не может исключать зарегистрированные работы');

    const updated = await tx.contract.update({
      where: { id: contractId },
      data: {
        customerId: customer.id,
        statusId: status.id,
        number: input.number,
        startsAt,
        endsAt,
      },
      include: { customer: true, base: true, status: true },
    });
    const diff = diffOf(existing, updated, ['number', 'startsAt', 'endsAt']);
    if (existing.customerId !== updated.customerId) {
      diff.customer = {
        from: { id: existing.customerId, name: existing.customer.name },
        to: { id: updated.customerId, name: updated.customer.name },
      };
    }
    if (existing.statusId !== updated.statusId) {
      diff.status = {
        from: { id: existing.statusId, code: existing.status.code, name: existing.status.name },
        to: { id: updated.statusId, code: updated.status.code, name: updated.status.name },
      };
    }
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.update',
      entityType: 'Contract',
      entityId: contractId,
      diff,
    });
    return updated;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

type ContractDocumentMime = (typeof PHOTO_TYPES)[number];
const CONTRACT_DOCUMENT_EXTENSIONS: Record<ContractDocumentMime, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
  'application/pdf': 'pdf',
};
/**
 * Формирует абсолютный путь к файлу документа договора в настроенной директории загрузок.
 */
const contractDocumentPath = (file: string) => fileURLToPath(new URL(file, config.uploadsDir));

/**
 * Определяет MIME-тип документа по сигнатуре содержимого файла, а не только по расширению имени; неподдерживаемый формат возвращает null.
 */
function detectContractDocumentType(buffer: Buffer): ContractDocumentMime | null {
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) return 'image/jpeg';
  if (buffer.length >= 8 && buffer.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'image/png';
  if (buffer.length >= 12 && buffer.toString('ascii', 0, 4) === 'RIFF' && buffer.toString('ascii', 8, 12) === 'WEBP') return 'image/webp';
  if (buffer.length >= 5 && buffer.toString('ascii', 0, 5) === '%PDF-') return 'application/pdf';
  return null;
}

/**
 * Очищает имя файла от управляющих символов и путей, ограничивает длину и проверяет, что имя не пустое.
 */
function contractDocumentName(name: string) {
  const cleaned = name.replace(/[\u0000-\u001f\u007f]/g, '').split(/[\\/]/).pop()?.trim() ?? '';
  const normalized = Array.from(cleaned).slice(0, 255).join('');
  if (!normalized) throw badRequest('Укажите имя файла');
  return normalized;
}

/**
 * Возвращает список файлов договора после проверки существования договора и доступа пользователя к его БПО.
 */
export async function listContractDocuments(actor: User, contractId: number) {
  const contract = await prisma.contract.findUnique({ where: { id: contractId }, select: { baseId: true } });
  if (!contract) throw notFound('Договор не найден');
  await assertBaseAccess(prisma, actor, contract.baseId);
  return prisma.contractDocument.findMany({
    where: { contractId },
    select: { id: true, name: true, mime: true, createdAt: true, createdBy: { select: { id: true, fullName: true } } },
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
  });
}

/**
 * Проверяет размер и фактический формат загружаемого файла, очищает имя и сохраняет документ, связанный с договором.
 */
export async function uploadContractDocument(actor: User, contractId: number, originalName: string, body: unknown) {
  if (!Buffer.isBuffer(body) || body.length === 0) throw badRequest('Файл не передан');
  if (body.length > PHOTO_MAX_BYTES) throw badRequest('Размер файла не должен превышать 5 МБ');
  const mime = detectContractDocumentType(body);
  if (!mime) throw badRequest('Поддерживаются файлы JPG, PNG, WebP или PDF');
  const name = contractDocumentName(originalName);
  const storedFile = `${contractId}-${randomUUID()}.${CONTRACT_DOCUMENT_EXTENSIONS[mime]}`;
  let fileCreated = false;
  try {
    return await prisma.$transaction(async (tx) => {
      const contract = await tx.contract.findUnique({ where: { id: contractId }, select: { baseId: true } });
      if (!contract) throw notFound('Договор не найден');
      await assertBaseAccess(tx, actor, contract.baseId);
      await mkdir(fileURLToPath(config.uploadsDir), { recursive: true });
      await writeFile(contractDocumentPath(storedFile), body);
      fileCreated = true;
      const document = await tx.contractDocument.create({
        data: { contractId, name, storedFile, mime, createdById: actor.id },
        select: { id: true, name: true, mime: true, createdAt: true },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.contract.document.upload',
        entityType: 'ContractDocument',
        entityId: document.id,
        diff: { name: { from: null, to: name }, mime: { from: null, to: mime } },
      });
      return document;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (fileCreated) await rm(contractDocumentPath(storedFile), { force: true });
    throw error;
  }
}

/**
 * Находит документ внутри указанного договора, проверяет доступ к БПО и возвращает данные документа.
 */
export async function getContractDocument(actor: User, contractId: number, documentId: number) {
  const document = await prisma.contractDocument.findFirst({
    where: { id: documentId, contractId },
    include: { contract: { select: { baseId: true } } },
  });
  if (!document) throw notFound('Документ договора не найден');
  await assertBaseAccess(prisma, actor, document.contract.baseId);
  return { path: contractDocumentPath(document.storedFile), mime: document.mime, name: document.name };
}

/**
 * Удаляет документ договора после проверки его принадлежности договору и прав пользователя; удаление выполняется безопасно через транзакцию.
 */
export async function deleteContractDocument(actor: User, contractId: number, documentId: number) {
  const document = await prisma.$transaction(async (tx) => {
    const existing = await tx.contractDocument.findFirst({
      where: { id: documentId, contractId },
      include: { contract: { select: { baseId: true } } },
    });
    if (!existing) throw notFound('Документ договора не найден');
    await assertBaseAccess(tx, actor, existing.contract.baseId);
    await tx.contractDocument.delete({ where: { id: documentId } });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.document.delete',
      entityType: 'ContractDocument',
      entityId: documentId,
      diff: { name: { from: existing.name, to: null }, mime: { from: existing.mime, to: null } },
    });
    return existing;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  await rm(contractDocumentPath(document.storedFile), { force: true });
}

/**
 * Создаёт дополнительное соглашение к договору после проверки доступа, существования договора и корректности статуса и дат.
 */
export async function createAddendum(actor: User, contractId: number, input: AddendumInput) {
  return prisma.$transaction(async (tx) => {
    const contract = await tx.contract.findUnique({ where: { id: contractId } });
    if (!contract) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, contract.baseId);
    const status = await tx.addendumStatus.findUnique({ where: { id: input.statusId } });
    if (!status?.isActive) throw badRequest('Статус дополнительного соглашения не найден или деактивирован');
    const addendum = await tx.contractAddendum.create({
      data: {
        contractId,
        statusId: input.statusId,
        number: input.number,
        startsAt: dateOnly(input.startsAt),
        endsAt: dateOnly(input.endsAt),
        description: input.description,
        createdById: actor.id,
      },
      include: { contract: true, status: true },
    });
    await audit(tx, { actorId: actor.id, action: 'organization.addendum.create', entityType: 'ContractAddendum', entityId: addendum.id });
    return addendum;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Добавляет новый тип работ в справочник. Операция доступна администратору и записывается в аудит.
 */
export async function createWorkType(actor: User, input: WorkTypeInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();
  return prisma.$transaction(async (tx) => {
    const workType = await tx.workType.create({ data: input });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.workType.create',
      entityType: 'WorkType',
      entityId: workType.id,
      diff: { code: { from: null, to: workType.code }, name: { from: null, to: workType.name } },
    });
    return workType;
  });
}

/**
 * Назначает или обновляет разрешение на выполнение конкретного типа работ в рамках договора либо дополнительного соглашения.
 */
export async function setContractPermission(
  actor: User,
  contractId: number,
  input: ContractPermissionInput,
  addendumId?: number,
) {
  return prisma.$transaction(async (tx) => {
    let contractIdForPermission = contractId;
    if (addendumId) {
      const addendum = await tx.contractAddendum.findUnique({
        where: { id: addendumId },
        include: { contract: true },
      });
      if (!addendum || addendum.contractId !== contractId) throw notFound('Дополнительное соглашение не найдено в этом договоре');
      await assertBaseAccess(tx, actor, addendum.contract.baseId);
      const workType = await tx.workType.findUnique({ where: { id: input.workTypeId } });
      if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
      const where = { addendumId_workTypeId: { addendumId, workTypeId: input.workTypeId } };
      const previous = await tx.addendumWorkPermission.findUnique({ where });
      const permission = await tx.addendumWorkPermission.upsert({
        where,
        update: { isAllowed: input.isAllowed },
        create: { addendumId, workTypeId: input.workTypeId, isAllowed: input.isAllowed },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.addendum.permission',
        entityType: 'AddendumWorkPermission',
        entityId: permission.id,
        diff: { isAllowed: { from: previous?.isAllowed ?? null, to: permission.isAllowed } },
      });
      return permission;
    }

    const contract = await tx.contract.findUnique({ where: { id: contractIdForPermission } });
    if (!contract) throw notFound('Договор не найден');
    await assertBaseAccess(tx, actor, contract.baseId);
    const workType = await tx.workType.findUnique({ where: { id: input.workTypeId } });
    if (!workType?.isActive) throw badRequest('Вид работ не найден или деактивирован');
    const where = { contractId_workTypeId: { contractId: contractIdForPermission, workTypeId: input.workTypeId } };
    const previous = await tx.contractWorkPermission.findUnique({ where });
    const permission = await tx.contractWorkPermission.upsert({
      where,
      update: { isAllowed: input.isAllowed },
      create: { contractId: contractIdForPermission, workTypeId: input.workTypeId, isAllowed: input.isAllowed },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.permission',
      entityType: 'ContractWorkPermission',
      entityId: permission.id,
      diff: { isAllowed: { from: previous?.isAllowed ?? null, to: permission.isAllowed } },
    });
    return permission;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
}

/**
 * Назначает скважине договорное основание на указанный период внутри транзакции. Проверяет доступ, пересечения периодов и соответствие договора/допсоглашения месторождению.
 */
async function assignWellBasisInTransaction(tx: Tx, actor: User, wellId: number, input: WellContractBasisInput) {
  const well = await tx.well.findUnique({ where: { id: wellId }, include: { mine: true } });
  if (!well?.isActive || !well.mine.isActive) throw notFound('Скважина или месторождение не найдены');
  await assertBaseAccess(tx, actor, well.mine.baseId);

  const startsAt = dateOnly(input.startsAt);
  const endsAt = input.endsAt ? dateOnly(input.endsAt) : null;
  const overlap = await tx.wellContractBasis.findFirst({
    where: {
      wellId,
      startsAt: { lte: endsAt ?? new Date('9999-12-31T00:00:00.000Z') },
      OR: [{ endsAt: null }, { endsAt: { gte: startsAt } }],
    },
  });
  if (overlap) throw conflict('У скважины уже есть договорное основание на пересекающийся период');

  const contractId = input.contractId ?? null;
  const addendumId = input.addendumId ?? null;
  if (contractId) {
    const contract = await tx.contract.findUnique({ where: { id: contractId } });
    if (!contract || contract.baseId !== well.mine.baseId) throw badRequest('Договор должен относиться к базе скважины');
    if (startsAt < contract.startsAt || (endsAt && endsAt > contract.endsAt)) throw badRequest('Период основания должен входить в период договора');
  } else if (addendumId) {
    const addendum = await tx.contractAddendum.findUnique({ where: { id: addendumId }, include: { contract: true } });
    if (!addendum || addendum.contract.baseId !== well.mine.baseId) {
      throw badRequest('Дополнительное соглашение должно относиться к договору базы скважины');
    }
    if (startsAt < addendum.startsAt || (endsAt && endsAt > addendum.endsAt)) {
      throw badRequest('Период основания должен входить в период дополнительного соглашения');
    }
  }
  const basis = await tx.wellContractBasis.create({
    data: {
      wellId,
      contractId,
      addendumId,
      currentWellId: endsAt === null ? wellId : null,
      startsAt,
      endsAt,
      operationId: randomUUID(),
    },
  });
  await audit(tx, { actorId: actor.id, action: 'organization.well.contractBasis', entityType: 'WellContractBasis', entityId: basis.id });
  return basis;
}

/**
 * Назначает одно договорное основание скважине в Serializable-транзакции; обрабатывает конфликты параллельного изменения.
 */
export async function assignWellBasis(actor: User, wellId: number, input: WellContractBasisInput) {
  try {
    return await prisma.$transaction((tx) => assignWellBasisInTransaction(tx, actor, wellId, input), {
      isolationLevel: Prisma.TransactionIsolationLevel.Serializable,
    });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Договорное основание изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Массово назначает одинаковое договорное основание выбранным скважинам в одной Serializable-транзакции.
 */
export async function assignWellBases(actor: User, input: BulkWellContractBasisInput) {
  try {
    return await prisma.$transaction(async (tx) => {
      const results = [];
      for (const wellId of input.wellIds) {
        results.push(await assignWellBasisInTransaction(tx, actor, wellId, input.basis));
      }
      return results;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && ['P2002', 'P2034'].includes(error.code)) {
      throw conflict('Договорное основание изменилось параллельно; обновите данные и повторите операцию');
    }
    throw error;
  }
}

/**
 * Регистрирует факт выполнения работы. Повторно проверяет допуск, сверяет скважину, заказчика, договор, статус и ответственных, затем сохраняет запись и связанные данные.
 */
export async function recordWork(actor: User, input: WorkExecutionInput) {
  try {
    return await prisma.$transaction(async (tx) => {
      const authorization = await checkWorkAuthorization(tx, actor, input);
      if (!authorization.authorized) throw badRequest(authorization.reason);
      if (input.customerSiteWorkId != null) {
        const [siteWork, contract] = await Promise.all([
          tx.customerSiteWork.findUnique({ where: { id: input.customerSiteWorkId }, select: { wellId: true, customerId: true } }),
          tx.contract.findUnique({ where: { id: authorization.contractId }, select: { customerId: true } }),
        ]);
        if (!siteWork || siteWork.wellId !== input.wellId || siteWork.customerId !== contract?.customerId) {
          throw badRequest('Работа на объекте должна относиться к той же скважине и заказчику');
        }
      }
      const status = await tx.workStatus.findUnique({ where: { id: input.statusId } });
      if (!status?.isActive) throw badRequest('Статус выполнения работ не найден или деактивирован');
      const responsibleIds = [...new Set(input.responsibleEmployeeIds ?? [])];
      const employees = responsibleIds.length
        ? await tx.employee.findMany({ where: { id: { in: responsibleIds } }, select: { id: true } })
        : [];
      if (employees.length !== responsibleIds.length) throw badRequest('Один или несколько ответственных сотрудников не найдены');
      const execution = await tx.workExecution.create({
        data: {
          wellId: input.wellId,
          customerSiteWorkId: input.customerSiteWorkId ?? null,
          workTypeId: input.workTypeId,
          contractId: authorization.contractId,
          addendumId: authorization.addendumId,
          performedAt: dateOnly(input.performedAt),
          statusId: status.id,
          description: input.description ?? null,
          createdById: actor.id,
          responsible: { create: responsibleIds.map((employeeId) => ({ employeeId })) },
        },
        include: { well: true, workType: true, status: true, responsible: { include: { employee: { include: { user: { select: { fullName: true } } } } } } },
      });
      await audit(tx, { actorId: actor.id, action: 'organization.work.record', entityType: 'WorkExecution', entityId: execution.id });
      return execution;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2034') {
      throw conflict('Условия выполнения работ изменились параллельно; повторно проверьте разрешение');
    }
    throw error;
  }
}

/**
 * Возвращает карточку сотрудника по ID его учётной записи с профилем, текущим назначением и связанными организационными данными.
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
          systemRoles: { where: { revokedAt: null, systemRole: { isActive: true } }, include: { systemRole: true } },
        },
      },
      assignments: {
        orderBy: { startsAt: 'desc' },
        include: { position: true, base: true, status: true, supervisor: { include: { user: { select: { fullName: true } } } }, manager: { include: { user: { select: { fullName: true } } } } },
      },
    },
  });
  if (!employee) throw notFound('Карточка сотрудника не найдена');
  if (!(await canViewEmployee(actor, employee))) throw forbidden();
  return employee;
}

/**
 * Возвращает историю организационных изменений сотрудника и его кадровых назначений после проверки существования карточки и доступа.
 */
export async function employeeHistory(actor: User, employeeId: number) {
  const employee = await prisma.employee.findUnique({
    where: { id: employeeId },
    include: { assignments: { select: { baseId: true, supervisorEmployeeId: true, activeEmployeeId: true } } },
  });
  if (!employee) throw notFound('Карточка сотрудника не найдена');
  if (!(await canViewEmployee(actor, employee))) throw forbidden();
  const changes = await prisma.organizationChange.findMany({
    where: { employeeId },
    include: { actor: { select: { id: true, fullName: true } } },
    orderBy: { createdAt: 'desc' },
  });
  return changes;
}

/**
 * Возвращает справочник системных ролей, отсортированный по коду.
 */
export async function listRoles() {
  return prisma.systemRole.findMany({ orderBy: { code: 'asc' } });
}

/**
 * Возвращает активные должности вместе с привязанными системными ролями, отсортированные по порядку отображения.
 */
export async function listPositions() {
  const items = await prisma.position.findMany({
    where: { isArchived: false },
    include: { systemRole: { select: { id: true, code: true, name: true, isActive: true } } },
    orderBy: [{ sortOrder: 'asc' }, { name: 'asc' }],
  });
  return items.map(({ systemRole, ...position }) => ({ ...position, systemRole }));
}
