import { todayInTimezone } from "@app/shared";

 /**
 * Преобразует строку даты YYYY-MM-DD в объект Date без привязки времени к локальному часовому поясу.
 */
export const dateOnly = (value: string) => new Date(`${value}T00:00:00.000Z`);
/**
 * Возвращает дату, предшествующую указанной; используется для закрытия предыдущего периода назначения.
 */
export const previousDay = (value: string) => {
  const date = dateOnly(value);
  date.setUTCDate(date.getUTCDate() - 1);
  return date;
};
/**
 * Возвращает текущую календарную дату в часовом поясе Europe/Moscow.
 */
export const today = () => todayInTimezone('Europe/Moscow');


