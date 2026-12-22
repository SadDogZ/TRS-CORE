import {
  isIsoDate,
  matches,
  object,
  int,
  oneOf,
  optionalId,
  optionalText,
  type Infer,
} from '@app/shared';

export type AssignmentInput = Infer<typeof assignmentSchema>;
export const assignmentSchema = object({
  track: oneOf(['TRS', 'R_AND_M'] as const),
  baseId: optionalId(),
  positionId: optionalId(),
  supervisorEmployeeId: optionalId(),
  managerId: optionalId(),
  startsAt: matches(
    (v): v is string => typeof v === 'string' && isIsoDate(v),
    'Укажите дату в формате ГГГГ-ММ-ДД',
  ),
  reason: optionalText(2000),
});

export const employeeManagerSchema = object({
  managerId: int({ min: 1 }),
});
export type EmployeeManagerInput = Infer<typeof employeeManagerSchema>;
