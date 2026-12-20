/**
 * Модуль: Organization / Shared / Utils / Date
 *
 * Назначение:
 * Общие операции с календарными датами.
 *
 * Основные механизмы:
 * - dateOnly — преобразование даты в UTC без локального смещения.
 * - previousDay — получение предыдущего календарного дня.
 * - today — получение текущей даты по московскому времени.
 */

import { todayInTimezone } from '@app/shared';

/**
 * Преобразует строку YYYY-MM-DD в Date без локального смещения.
 */
export const dateOnly = (value: string) =>
  new Date(`${value}T00:00:00.000Z`);

/**
 * Возвращает предыдущий календарный день.
 */
export const previousDay = (value: string) => {
  const date = dateOnly(value);
  date.setUTCDate(date.getUTCDate() - 1);
  return date;
};

/**
 * Возвращает текущую календарную дату по московскому времени.
 */
export const today = () => todayInTimezone('Europe/Moscow');