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
import { assignmentSchema } from './employees/assignments/assignments.schemas';
import { code, dateValue } from './shared/constants';









export const employeeManagerSchema = object({
  managerId: int({ min: 1 }),
});
export type EmployeeManagerInput = Infer<typeof employeeManagerSchema>;







export const personnelCreateSchema = object({
  user: createUserSchema,
  assignment: assignmentSchema,
});
export type PersonnelCreateInput = Infer<typeof personnelCreateSchema>;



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

export const accountRolesSchema = object({
  roles: matches(
    (v): v is (typeof ORG_ROLE_CODES)[number][] =>
      Array.isArray(v) && v.every((item) => typeof item === 'string' && ORG_ROLE_CODES.includes(item as (typeof ORG_ROLE_CODES)[number])),
    'Список содержит неизвестную системную роль',
  ),
});
export type AccountRolesInput = Infer<typeof accountRolesSchema>;




export const workAuthorizationSchema = object({
  wellId: int({ min: 1 }),
  workTypeId: int({ min: 1 }),
  performedAt: matches(
    (v): v is string => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v) && !Number.isNaN(Date.parse(`${v}T00:00:00Z`)),
    'Укажите дату в формате ГГГГ-ММ-ДД',
  ),
});
export type WorkAuthorizationInput = Infer<typeof workAuthorizationSchema>;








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






export const workTypeSchema = object({
  code,
  name: text({ max: 150 }),
  requiresContractPermission: bool(),
});
export type WorkTypeInput = Infer<typeof workTypeSchema>;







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
