
import {
  bool,
  createUserSchema,
  isIsoDate,
  int,
  matches,
  object,
  oneOf,
  optional,
  optionalId,
  optionalText,
  text,
  type Infer,
} from '@app/shared';
import { dateValue } from '../shared/constants.js';

export const workAuthorizationSchema = object({
  wellId: int({ min: 1 }),
  workTypeId: int({ min: 1 }),
  performedAt: matches(
    (v): v is string => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v) && !Number.isNaN(Date.parse(`${v}T00:00:00Z`)),
    'Укажите дату в формате ГГГГ-ММ-ДД',
  ),
});
export type WorkAuthorizationInput = Infer<typeof workAuthorizationSchema>;


export const workExecutionSchema = object({
  wellId: int({ min: 1 }),
  customerSiteWorkId: optionalId(),
  workTypeId: int({ min: 1 }),
  performedAt: dateValue,
  statusId: int({ min: 1 }),
  description: optionalText(10000),
  responsibleEmployeeIds: optional(
    matches(
      (v): v is number[] => Array.isArray(v) && v.every((item) => Number.isInteger(item) && item > 0),
      'Ожидается список идентификаторов сотрудников',
    ),
  ),
});
export type WorkExecutionInput = Infer<typeof workExecutionSchema>;