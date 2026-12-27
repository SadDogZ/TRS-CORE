import type { Prisma, User } from '@prisma/client';
import {
  CREDENTIAL_STATUSES,
  type CreateUserRequest,
  type CredentialStatus,
  type Paginated,
  type UiSettings,
  type UpdateProfileRequest,
  type UpdateUserRequest,
  type UserListItemDto,
  USER_LIST_FILTERS,
} from '@app/shared';
import { prisma, withPosition, type UserWithPosition } from '../../core/db.js';
import { forbidden, badRequest, conflict, notFound } from '../../core/errors.js';
import { toUserDto } from '../../core/mappers.js';
import { audit, diffOf } from '../../core/audit.js';
import { hashPassword } from '../auth/auth.service.js';
import { ensureUserCredentials } from '../credentials/credentials.service.js';
import { daysBetween } from '@app/shared';
import { statusWhere, visibleCredentialWhere } from '../credentials/filters.js';
import { getDateContext } from '../../core/settings.js';
import { assertCanEditEmployee, assertManageableEmployee, assertPositionAssignable, assertScopedAccountFieldsEditable, assertEmployeeBaseAssignable } from '../organization/employees/employees.access.js';
import { roleCodes, isAdministrator } from '../organization/shared/access/roles.js';
import { ensureEmployeeAndLegacyRole, updateEmployeePosition } from '../organization/employees/employees.service.js';
import { assignEmployeeInTransaction } from '../organization/employees/assignments/assignments.service.js';
import type { PersonnelCreateInput } from './users.schemas.js';
import type { AssignmentInput } from '../organization/employees/assignments/assignments.schemas.js';

const PROFILE_FIELDS = ['fullName', 'positionId', 'phone', 'email', 'isActive'] as const;
const AUDIT_FIELDS = ['fullName', 'login', 'position', 'phone', 'email', 'isActive'];
const auditView = (u: UserWithPosition) => ({ ...u, position: u.position?.name ?? null });

async function assertPosition(positionId: number | null | undefined) {
  if (!positionId) return;
  if (!(await prisma.position.findUnique({ where: { id: positionId } }))) {
    throw badRequest('Ошибка валидации', { positionId: 'Должность не найдена' });
  }
}

async function findActiveUser(id: number): Promise<UserWithPosition> {
  const user = await prisma.user.findFirst({ where: { id, isDeleted: false }, include: withPosition });
  if (!user) throw notFound('Пользователь не найден');
  return user;
}

async function hasAdminGrant(userId: number) {
  return !!(await prisma.userSystemRole.findFirst({ where: { userId, revokedAt: null, systemRole: { code: 'ADMIN', isActive: true } }, select: { id: true } }));
}

async function assertNotLastAdmin(userId: number) {
  const otherAdmins = await prisma.userSystemRole.count({ where: { userId: { not: userId }, revokedAt: null, user: { isDeleted: false, isActive: true }, systemRole: { code: 'ADMIN', isActive: true } } });
  if (otherAdmins === 0) throw badRequest('Нельзя лишить систему последнего администратора');
}

interface ListQuery {
  q?: string;
  positionId?: number;
  filter?: (typeof USER_LIST_FILTERS)[number];
  page: number;
  pageSize: number;
}

export async function list(query: ListQuery): Promise<Paginated<UserListItemDto>> {
  const { settings, today } = await getDateContext();
  const hasStatus = (status: CredentialStatus): Prisma.UserWhereInput => ({
    credentials: {
      some: {
        isMarkedForDeletion: false,
        credential: { isArchived: false },
        ...statusWhere(status, today, settings),
      },
    },
  });
  const filterWhere: Record<NonNullable<ListQuery['filter']>, Prisma.UserWhereInput> = {
    all: {},
    hasRed: hasStatus('RED'),
    hasYellow: hasStatus('YELLOW'),
    hasWhite: hasStatus('WHITE'),
  };
  const where: Prisma.UserWhereInput = {
    isDeleted: false,
    ...filterWhere[query.filter ?? 'all'],
    ...(query.positionId && { positionId: query.positionId }),
    ...(query.q && { OR: [{ fullName: { contains: query.q } }, { login: { contains: query.q } }] }),
  };

  const [users, total] = await Promise.all([
    prisma.user.findMany({
      where,
      include: withPosition,
      orderBy: { fullName: 'asc' },
      skip: (query.page - 1) * query.pageSize,
      take: query.pageSize,
    }),
    prisma.user.count({ where }),
  ]);

  // Количество записей по статусам для пользователей на странице — по запросу на статус
  const ids = users.map((u) => u.id);
  const counts = new Map<number, UserListItemDto['counts']>(
    ids.map((id) => [id, { GREEN: 0, YELLOW: 0, RED: 0, WHITE: 0, total: 0 }]),
  );
  if (ids.length > 0) {
    await Promise.all(
      CREDENTIAL_STATUSES.map(async (status) => {
        const groups = await prisma.userCredential.groupBy({
          by: ['userId'],
          where: { ...visibleCredentialWhere, userId: { in: ids }, ...statusWhere(status, today, settings) },
          _count: { _all: true },
        });
        for (const g of groups) {
          const c = counts.get(g.userId)!;
          c[status] = g._count._all;
          c.total += g._count._all;
        }
      }),
    );
  }

  return {
    items: users.map((u) => ({ ...toUserDto(u), counts: counts.get(u.id)! })),
    total,
    page: query.page,
    pageSize: query.pageSize,
  };
}

/** Короткий список для выбора получателя сообщения. */
export async function listOptions() {
  return prisma.user.findMany({
    where: { isDeleted: false, isActive: true },
    select: { id: true, fullName: true, login: true },
    orderBy: { fullName: 'asc' },
  });
}

export async function archive(query: ListQuery): Promise<Paginated<UserListItemDto>> {
  return list({ ...query, filter: query.filter, page: query.page, pageSize: query.pageSize, q: query.q, positionId: query.positionId } as ListQuery & { includeDeleted: true });
}

export async function dependencies(id: number) {
  const user = await prisma.user.findUnique({ where: { id }, select: { id: true, fullName: true, isDeleted: true } });
  if (!user) throw notFound('Пользователь не найден');
  const [credentials, notifications, messages, audit, scheduleIntervals, radarCards, ifo] = await Promise.all([
    prisma.userCredential.count({ where: { userId: id } }), prisma.notification.count({ where: { userId: id } }),
    prisma.message.count({ where: { senderId: id } }), prisma.auditLog.count({ where: { OR: [{ actorId: id }, { targetUserId: id }] } }),
    prisma.workScheduleInterval.findMany({ where: { userId: id }, select: { startDate: true, endDate: true } }), prisma.radarCard.count({ where: { userId: id } }), prisma.ifoProposal.count({ where: { proposerId: id } }),
  ]);
  const schedules = scheduleIntervals.reduce((count, interval) => count + daysBetween(interval.startDate.toISOString().slice(0, 10), interval.endDate.toISOString().slice(0, 10)) + 1, 0);
  return { user, dependencies: { credentials, notifications, messages, audit, schedules, radarCards, ifo } };
}

export async function unlock(actor: User, id: number) {
  await findActiveUser(id);
  const updated = await prisma.user.update({ where: { id }, data: { isActive: true, tokenVersion: { increment: 1 } }, include: withPosition });
  await audit(prisma, { actorId: actor.id, action: 'user.unlock', entityType: 'User', entityId: id, targetUserId: id });
  return toUserDto(updated);
}

export async function restore(actor: User, id: number) {
  const user = await prisma.user.findUnique({ where: { id }, include: withPosition });
  if (!user) throw notFound('Пользователь не найден');
  const updated = await prisma.user.update({ where: { id }, data: { isDeleted: false, isActive: true, tokenVersion: { increment: 1 } }, include: withPosition });
  await audit(prisma, { actorId: actor.id, action: 'user.restore', entityType: 'User', entityId: id, targetUserId: id });
  return toUserDto(updated);
}


export async function getById(id: number) {
  return toUserDto(await findActiveUser(id));
}

/** Карточка сотрудника для менеджера/координатора в рамках их зоны ответственности (не ADMIN-only). */
export async function getByEmployeeId(actor: User, employeeId: number) {
  const employee = await assertManageableEmployee(actor, employeeId);
  return getById(employee.userId);
}

/** Редактирование карточки сотрудника в рамках зоны ответственности менеджера/координатора. */
export async function updateByEmployeeId(actor: User, employeeId: number, input: UpdateUserRequest) {
  const employee = await assertCanEditEmployee(actor, employeeId);
  if (input.login !== undefined) throw forbidden();
  await assertScopedAccountFieldsEditable(actor, input);
  return update(actor, employee.userId, input);
}

/** Создание сотрудника менеджером: база назначения должна входить в зону ответственности менеджера. */
export async function createPersonnelScoped(actor: User, input: PersonnelCreateInput) {
  await assertEmployeeBaseAssignable(actor, input.assignment.baseId ?? null);
  const userRole = await assertPositionAssignable(actor, input.user.positionId);
  if (userRole === 'ADMIN') throw forbidden();
  if (input.assignment.positionId !== undefined && input.assignment.positionId !== input.user.positionId) {
    throw badRequest('Должность учётной записи должна совпадать с должностью кадрового назначения');
  }
  return createUser(actor, input.user, input.assignment);
}

// ---------- Изменение ----------

async function createUser(actor: User, input: CreateUserRequest, assignment?: AssignmentInput) {
  if (await prisma.user.findUnique({ where: { login: input.login } })) {
    throw conflict('Login already exists');
  }
  await assertPosition(input.positionId);
  const passwordHash = await hashPassword(input.password);
  const user = await prisma.$transaction(async (tx) => {
    const created = await tx.user.create({
      data: {
        fullName: input.fullName,
        login: input.login,
        passwordHash,
        positionId: input.positionId,
        phone: input.phone ?? null,
        email: input.email ?? null,
        mustChangePassword: true,
      },
      include: withPosition,
    });
    const adminRole = await tx.systemRole.findUnique({ where: { code: 'ADMIN' } });
    const isAdminInitiator = adminRole
      ? await tx.userSystemRole.findFirst({ where: { userId: actor.id, systemRoleId: adminRole.id, revokedAt: null }, select: { id: true } })
      : null;
    const employee = await ensureEmployeeAndLegacyRole(tx, created, actor.id, !!isAdminInitiator);
    await ensureUserCredentials(tx, created.id);
    if (assignment) await assignEmployeeInTransaction(tx, actor, employee.id, assignment);
    await audit(tx, {
      actorId: actor.id,
      action: 'user.create',
      entityType: 'User',
      entityId: created.id,
      targetUserId: created.id,
      diff: diffOf(null, auditView(created), AUDIT_FIELDS.filter((f) => f !== 'isActive')),
    });
    return created;
  });
  return toUserDto(await prisma.user.findUniqueOrThrow({ where: { id: user.id }, include: withPosition }));
}

export async function create(actor: User, input: CreateUserRequest) {
  return createUser(actor, input);
}

export async function createPersonnel(actor: User, input: PersonnelCreateInput) {
  if (input.assignment.positionId !== undefined && input.assignment.positionId !== input.user.positionId) {
    throw badRequest('Должность учётной записи должна совпадать с должностью кадрового назначения');
  }
  return createUser(actor, input.user, input.assignment);
}

export async function update(actor: User, id: number, input: UpdateUserRequest) {
  const existing = await findActiveUser(id);
  const actorIsAdmin = isAdministrator(actor, await roleCodes(prisma, actor.id));
  if ((await hasAdminGrant(id)) && !actorIsAdmin) throw forbidden();
  if (actor.id === id && !actorIsAdmin && (input.positionId !== undefined || input.isActive !== undefined)) throw forbidden();
  if (actor.id === id && input.isActive === false) throw badRequest('Нельзя заблокировать самого себя');
  if ((await hasAdminGrant(id)) && input.isActive === false) await assertNotLastAdmin(id);
  if (input.login && input.login !== existing.login) {
    const duplicate = await prisma.user.findUnique({ where: { login: input.login }, select: { id: true } });
    if (duplicate && duplicate.id !== id) throw conflict('Login already exists');
  }
  await assertPosition(input.positionId);
  const data: Prisma.UserUncheckedUpdateInput = {};
  for (const field of PROFILE_FIELDS) if (input[field] !== undefined) (data as Record<string, unknown>)[field] = input[field];
  if (input.login !== undefined) data.login = input.login;
  if (input.isActive !== undefined && input.isActive !== existing.isActive) data.tokenVersion = { increment: 1 };
  await prisma.$transaction(async (tx) => {
    const updated = await tx.user.update({ where: { id }, data, include: withPosition });
    if (input.positionId !== undefined && input.positionId !== existing.positionId) await updateEmployeePosition(tx, updated, input.positionId, actor.id);
    await ensureUserCredentials(tx, id);
    await audit(tx, { actorId: actor.id, action: 'user.update', entityType: 'User', entityId: id, targetUserId: id, diff: diffOf(auditView(existing), auditView(updated), AUDIT_FIELDS) });
  });
  return toUserDto(await prisma.user.findUniqueOrThrow({ where: { id }, include: withPosition }));
}

export async function softDelete(actor: User, id: number) {
  const existing = await findActiveUser(id);
  if (actor.id === id) throw badRequest('Нельзя удалить самого себя');
  if (await hasAdminGrant(id)) await assertNotLastAdmin(id);
  await prisma.$transaction(async (tx) => {
    await tx.user.update({
      where: { id },
      data: { isDeleted: true, isActive: false, tokenVersion: { increment: 1 } },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'user.delete',
      entityType: 'User',
      entityId: id,
      targetUserId: id,
      diff: { isDeleted: { from: false, to: true } },
    });
  });
}

export async function resetPassword(actor: User, id: number, password: string) {
  await findActiveUser(id);
  const passwordHash = await hashPassword(password);
  await prisma.$transaction(async (tx) => {
    await tx.user.update({
      where: { id },
      data: { passwordHash, mustChangePassword: true, tokenVersion: { increment: 1 } },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'user.resetPassword',
      entityType: 'User',
      entityId: id,
      targetUserId: id,
    });
  });
}

// ---------- Собственный профиль ----------

export async function updateProfile(user: UserWithPosition, input: UpdateProfileRequest) {
  const data: Prisma.UserUpdateInput = {};
  if (input.phone !== undefined) data.phone = input.phone;
  if (input.email !== undefined) data.email = input.email;
  const updated = await prisma.$transaction(async (tx) => {
    const row = await tx.user.update({ where: { id: user.id }, data, include: withPosition });
    await audit(tx, {
      actorId: user.id,
      action: 'profile.update',
      entityType: 'User',
      entityId: user.id,
      targetUserId: user.id,
      diff: diffOf(user, row, ['phone', 'email']),
    });
    return row;
  });
  return toUserDto(updated);
}

export async function updateUiSettings(user: User, input: UiSettings) {
  const current = (user.uiSettings ?? {}) as UiSettings;
  const updated = await prisma.user.update({
    where: { id: user.id },
    data: { uiSettings: { ...current, ...input } },
    include: withPosition,
  });
  return toUserDto(updated);
}
