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
import { assignmentSchema } from '../organization/employees/assignments/assignments.schemas';

export const personnelCreateSchema = object({
  user: createUserSchema,
  assignment: assignmentSchema,
});
export type PersonnelCreateInput = Infer<typeof personnelCreateSchema>;



