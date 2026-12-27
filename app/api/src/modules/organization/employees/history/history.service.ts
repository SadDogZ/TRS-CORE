import type { User } from "@prisma/client";
import { prisma } from "../../../../core/db.js";
import { forbidden, notFound } from "../../../../core/errors.js";
import { canViewEmployee } from "../employees.access";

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