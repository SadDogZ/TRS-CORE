
import {
  bool,
  isIsoDate,
  int,
  matches,
  object,
  optional,
  optionalText,
  text,
  type Infer,
} from '@app/shared';

export const mineSchema = object({
  name: text({ max: 150 }),
});

export const wellSchema = object({
  name: text({ max: 150 }),
  code: optionalText(50),
  clusterNumber: optionalText(50),
});

export const padUpdateSchema = object({
  name: optional(text({ max: 150 })),
  isActive: optional(bool()),
});

export const padSchema = object({
  name: text({ max: 150 }),
});

export const mineCoordinatorSchema = object({
  coordinatorEmployeeId: int({ min: 1 }),
  startsAt: matches(
    (v): v is string => typeof v === 'string' && isIsoDate(v),
    'Укажите дату в формате ГГГГ-ММ-ДД',
  ),
  reason: optionalText(2000),
});
export type MineInput = Infer<typeof mineSchema>;
export type WellInput = Infer<typeof wellSchema>;
export type PadUpdateInput = Infer<typeof padUpdateSchema>;
export type PadInput = Infer<typeof padSchema>;
export type MineCoordinatorInput = Infer<typeof mineCoordinatorSchema>;

