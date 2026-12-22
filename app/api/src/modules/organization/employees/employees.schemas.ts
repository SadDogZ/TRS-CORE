import {
  object,
  optionalText,
  text,
  type Infer,
} from '@app/shared';


export type EmployeeProfileInput = Infer<typeof employeeProfileSchema>;
export const employeeProfileSchema = object({
  fullName: text({ max: 200 }),
  phone: optionalText(50),
  email: optionalText(150),
});