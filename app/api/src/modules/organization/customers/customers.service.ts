import { Prisma, type User } from "@prisma/client";
import { actorBase } from "../shared/access/base-access.js";
import type { Database } from "../shared/types.js";
import { isAdministrator, roleCodes } from "../shared/access/roles.js";
import { prisma } from "../../../core/db.js";
import { forbidden, notFound } from "../../../core/errors.js";
import { audit, diffOf } from "../../../core/audit.js";
import type { CustomerUpdateInput } from "./objects/object.schemas";
import type { CustomerInput } from "./customers.schemas";


/**
 * Определяет список БПО, данные которых доступны пользователю: администратору — все активные базы, менеджеру — его база, координатору — базы закреплённых объектов заказчика.
 */
export async function customerScopeBaseIds(tx: Database, actor: User, roles: string[]) {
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