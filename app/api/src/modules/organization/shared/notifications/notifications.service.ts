import type { Tx } from "../../../../core/db.js";

/**
 * Создаёт уведомления для указанных пользователей о выполненном организационном действии; используется внутренними операциями сервиса.
 */
export async function notifyUsers(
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