import { addDays, DEFAULT_TIMEZONE } from '@app/shared';
import { toDbDate } from '../../core/dates.js';
import { getDateContext } from '../../core/settings.js';
import { prisma } from '../../core/db.js';
import { logger } from '../../core/logger.js';
import { checkExpiryNotifications, sendAdminEmailDigest } from './notifications.service.js';

const RUN_HOUR = 8;
const TICK_MS = 10 * 60 * 1000;

export async function blockExpiredUsers() {
  if (process.env.AUTO_BLOCK_EXPIRED !== 'true') return 0;
  const { today } = await getDateContext();
  const cutoff = toDbDate(addDays(today, -7));
  const result = await prisma.user.updateMany({
    where: {
      isDeleted: false,
      isActive: true,
      systemRoles: { none: { revokedAt: null, systemRole: { code: 'ADMIN', isActive: true } } },
      credentials: {
        some: {
          expiryDate: { not: null, lte: cutoff },
          isMarkedForDeletion: false,
          credential: { isArchived: false },
        },
      },
    },
    data: { isActive: false, tokenVersion: { increment: 1 } },
  });
  return result.count;
}

export async function runExpiryCheck() {
  const created = await checkExpiryNotifications();
  const emails = await sendAdminEmailDigest();
  const blocked = await blockExpiredUsers();
  logger.info(`Проверка сроков: уведомлений ${created}, писем ${emails}, автоблокировано ${blocked}`);
}

function moscowNow() {
  const parts = new Intl.DateTimeFormat('en-CA', { timeZone: DEFAULT_TIMEZONE, year: 'numeric', month: '2-digit', day: '2-digit', hour: '2-digit', hourCycle: 'h23' }).formatToParts(new Date());
  const get = (type: string) => parts.find((p) => p.type === type)?.value ?? '';
  return { date: `${get('year')}-${get('month')}-${get('day')}`, hour: Number(get('hour')) };
}

export function scheduleExpiryCheck() {
  let lastRunDate = '';
  const run = () => runExpiryCheck().catch((err) => logger.error('Ошибка проверки сроков', err));
  run();
  const timer = setInterval(() => { const now = moscowNow(); if (now.hour >= RUN_HOUR && now.date !== lastRunDate) { lastRunDate = now.date; run(); } }, TICK_MS);
  timer.unref();
}
