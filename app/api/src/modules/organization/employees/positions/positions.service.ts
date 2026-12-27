import { prisma } from "../../../../core/db.js";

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

