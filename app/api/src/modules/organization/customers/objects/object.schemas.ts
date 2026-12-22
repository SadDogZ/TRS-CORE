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


export type CustomerUpdateInput = Infer<typeof customerUpdateSchema>;
export type CustomerRepresentativeInput = Infer<typeof customerRepresentativeSchema>;

export const customerUpdateSchema = object({
  name: text({ max: 200 }),
  code: optionalText(50),
  address: optionalText(300),
  comments: optionalText(10000),
  isActive: optional(bool()),
});

export const customerRepresentativeSchema = object({
  fullName: text({ max: 200 }),
  phone: optionalText(50),
  email: optionalText(150),
  relationship: optionalText(200),
  comments: optionalText(10000),
});

export const customerObjectSchema = object({
  name: text({ max: 200 }),
  relationship: text({ max: 200 }),
  contractId: optionalId(),
  comments: optionalText(10000),
  status: text({ max: 50 }),
  isActive: optional(bool()),
});
export type CustomerObjectInput = Infer<typeof customerObjectSchema>;

export const customerObjectCoordinatorAssignmentSchema = object({
  coordinatorEmployeeId: int({ min: 1 }),
  startsAt: matches(
    (v): v is string => typeof v === 'string' && isIsoDate(v),
    'Укажите дату в формате ГГГГ-ММ-ДД',
  ),
  comment: optionalText(2000),
});
export type CustomerObjectCoordinatorAssignmentInput = Infer<typeof customerObjectCoordinatorAssignmentSchema>;


