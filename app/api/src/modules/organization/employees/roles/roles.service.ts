import { Prisma, type User } from "@prisma/client";
import { EXCLUSIVE_ORG_ROLES } from "../../shared/constants.js";
import { prisma } from "../../../../core/db.js";
import { notFound,badRequest,conflict} from "../../../../core/errors.js";
import { audit } from "../../../../core/audit.js";
import type { SYSTEM_ROLE_CODES } from "@app/shared";
import { randomUUID } from "crypto";
import type { AccountRolesInput } from "./roles.schemas";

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

/**
 * Возвращает справочник системных ролей, отсортированный по коду.
 */
export async function listRoles() {
  return prisma.systemRole.findMany({ orderBy: { code: 'asc' } });
}