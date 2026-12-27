import {
  matches,
  object,
  type Infer,
} from '@app/shared';
import { ORG_ROLE_CODES } from '../../shared/constants.js';



export const accountRolesSchema = object({
  roles: matches(
    (v): v is (typeof ORG_ROLE_CODES)[number][] =>
      Array.isArray(v) && v.every((item) => typeof item === 'string' && ORG_ROLE_CODES.includes(item as (typeof ORG_ROLE_CODES)[number])),
    'Список содержит неизвестную системную роль',
  ),
});
export type AccountRolesInput = Infer<typeof accountRolesSchema>;