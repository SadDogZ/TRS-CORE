import { Prisma, type User } from "@prisma/client";
import { SYSTEM_ROLE_CODES,SYSTEM_ROLE_DIRECTORY, } from "../../../../../../shared/core/roles.js";
import { prisma } from "../../../core/db.js";
import { roleCodes,isAdministrator } from "../shared/access/roles.js";
import { ASSIGNMENT_STATUSES, INITIAL_BASES, INITIAL_POSITIONS, INITIAL_WORK_TYPES, WORKFLOW_STATUSES } from "../shared/constants.js";
import { conflict, forbidden,notFound } from "../../../core/errors.js";
import { diffOf,audit } from "../../../core/audit.js";
import type { StatusCatalogInput, StatusCatalogUpdateInput, WorkTypeInput, WorkTypeUpdateInput } from './catalog.schemas';
import type { StatusCategory } from '../shared/types.js';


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

export async function createWorkType(actor: User, input: WorkTypeInput) {
  const roles = await roleCodes(prisma, actor.id);
  if (!isAdministrator(actor, roles)) throw forbidden();

  return prisma.$transaction(async (tx) => {
    const created = await tx.workType.create({
      data: {
        code: input.code,
        name: input.name,
        requiresContractPermission: input.requiresContractPermission,
      },
    });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.workType.create',
      entityType: 'WorkType',
      entityId: created.id,
      diff: {
        code: { from: null, to: created.code },
        name: { from: null, to: created.name },
        requiresContractPermission: { from: null, to: created.requiresContractPermission },
      },
    });
    return created;
  }).catch((error: unknown) => {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === 'P2002') {
      throw conflict('Вид работ с таким кодом уже существует');
    }
    throw error;
  });
}
