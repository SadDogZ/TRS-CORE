import { fileURLToPath } from "url";
import type { CustomerRepresentativeInput } from "../customers/objects/object.schemas";
import type { ContractDocumentMime } from "./types.js";
import { config } from "../../../core/config.js";
import { isIsoDate, matches, text } from "@app/shared";

export const EXPECTED_SUPERVISOR: Record<string, string> = {
  COORDINATOR: 'MANAGER',
  EMPLOYEE: 'COORDINATOR',
  MECHANIC: 'SENIOR_MECHANIC',
  SHOP_FOREMAN: 'MECHANIC',
  SHOP_EMPLOYEE: 'SHOP_FOREMAN',
};

export const EXCLUSIVE_ORG_ROLES = [
  'MANAGER',
  'COORDINATOR',
  'SENIOR_MECHANIC',
  'MECHANIC',
  'SHOP_FOREMAN',
  'SHOP_EMPLOYEE',
] as const;


export const INITIAL_BASES = [
  { name: 'Нижневартовск', code: 'NZV_BPO' },
  { name: 'Астрахань', code: 'ASTR_BPO' },
  { name: 'Усинск', code: 'USI_BPO' },
  { name: 'Новый Уренгой', code: 'NUR_BPO' },
  { name: 'Южно-Сахалинск', code: 'YSH_BPO' },
] as const;

/** Должности рабочей области TRS/R&M. Имена совпадают с демо-сидом; системная роль задаёт права доступа. */
export const INITIAL_POSITIONS = [
  ['Менеджер БПО', 'MANAGER'],
  ['Координатор проекта', 'COORDINATOR'],
  ['Техник по бурению, категория 1', 'EMPLOYEE'],
  ['Техник по бурению, категория 2', 'EMPLOYEE'],
  ['Техник по бурению, категория 3', 'EMPLOYEE'],
  ['Инженер по бурению, категория 1', 'EMPLOYEE'],
  ['Инженер по бурению, категория 2', 'EMPLOYEE'],
  ['Инженер по бурению, категория 3', 'EMPLOYEE'],
  ['Инженер по бурению, без категории', 'EMPLOYEE'],
  ['Руководитель группы', 'EMPLOYEE'],
  ['Старший инженер по бурению', 'EMPLOYEE'],
  ['Старший механик', 'SENIOR_MECHANIC'],
  ['Механик', 'MECHANIC'],
  ['Мастер цеха', 'SHOP_FOREMAN'],
  ['Слесарь, категория 1', 'SHOP_EMPLOYEE'],
  ['Слесарь, категория 2', 'SHOP_EMPLOYEE'],
  ['Слесарь, категория 3', 'SHOP_EMPLOYEE'],
] as const;

export const INITIAL_WORK_TYPES = [
  { code: 'CASING_RUN', name: 'Спуск ОК' },
  { code: 'LINER_RUN', name: 'Спуск хвостовика' },
  { code: 'COMPLETION', name: 'Заканчивание' },
] as const;


export const ASSIGNMENT_STATUSES = [
  ['ACTIVE', 'Действующее', 1],
  ['CLOSED', 'Закрыто', 2],
  ['TRANSFERRED', 'Переведено', 3],
] as const;

export const WORKFLOW_STATUSES = {
  contract: [
    ['DRAFT', 'Черновик', false, 1],
    ['ACTIVE', 'Действует', true, 2],
    ['CLOSED', 'Закрыт', false, 3],
    ['ARCHIVED', 'В архиве', false, 4],
  ],
  addendum: [
    ['DRAFT', 'Черновик', false, 1],
    ['ACTIVE', 'Действует', true, 2],
    ['CLOSED', 'Закрыто', false, 3],
  ],
  work: [
    ['PLANNED', 'Запланирована', 1],
    ['IN_PROGRESS', 'Выполняется', 2],
    ['COMPLETED', 'Завершена', 3],
    ['CANCELLED', 'Отменена', 4],
  ],
} as const;

/**
 * Нормализует текст для сравнения: заменяет null/undefined пустой строкой, удаляет пробелы по краям и приводит к нижнему регистру.
 */
export const normalize = (value: string | null | undefined) => (value ?? '').trim().toLowerCase();
/**
 * Формирует ключ уникальности представителя заказчика из ФИО, телефона, электронной почты и типа связи.
 */
export const representativeDedupKey = (input: CustomerRepresentativeInput) =>
  `${normalize(input.fullName)}|${normalize(input.phone)}|${normalize(input.email)}|${normalize(input.relationship)}`;

export const CONTRACT_DOCUMENT_EXTENSIONS: Record<ContractDocumentMime, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
  'application/pdf': 'pdf',
};


/**
 * Формирует абсолютный путь к файлу документа договора в настроенной директории загрузок.
 */
export const contractDocumentPath = (file: string) => fileURLToPath(new URL(file, config.uploadsDir));
export const FIELDS = ['name', 'validityMonths', 'sortOrder', 'isArchived'] as const;
export const categories = ['assignment', 'contract', 'addendum', 'work'] as const;


export const code = text({
  max: 50,
  pattern: [/^[A-Z][A-Z0-9_]*$/, 'Код должен состоять из заглавных латинских букв, цифр и _'],
})

export const dateValue = matches(
  (v): v is string => typeof v === 'string' && isIsoDate(v),
  'Укажите дату в формате ГГГГ-ММ-ДД',
);

export const ORG_ROLE_CODES = [
  'ADMIN',
  'MANAGER',
  'COORDINATOR',
  'SENIOR_MECHANIC',
  'MECHANIC',
  'SHOP_FOREMAN',
  'SHOP_EMPLOYEE',
  'EMPLOYEE',
] as const;