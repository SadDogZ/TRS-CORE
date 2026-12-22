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
