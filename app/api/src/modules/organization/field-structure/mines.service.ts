
import { Prisma, type User } from "@prisma/client";
import { prisma } from "../../../core/db.js";
import { forbidden,notFound,conflict,badRequest } from "../../../core/errors.js";
import { actorBase, assertBaseAccess } from "../shared/access/base-access.js";
import { hasSystemRole, isAdministrator, roleCodes } from "../shared/access/roles.js";
import { currentAssignment } from "../employees/assignments/assignments.service";
import { audit,diffOf } from "../../../core/audit.js";
import type { MineInput,WellInput,PadUpdateInput, PadInput,MineCoordinatorInput } from "./mine.schemas";
import { randomUUID } from "node:crypto";
import { dateOnly, previousDay, today } from "../shared/utils/date-utils.js";
import { notifyUsers } from "../shared/notifications/notifications.service";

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
export async function assertMineReadable(actor: User, mineId: number) {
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