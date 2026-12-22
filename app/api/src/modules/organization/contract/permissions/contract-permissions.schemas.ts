import {
  bool,
  int,
  object,
  type Infer,
} from '@app/shared';


export type ContractPermissionInput = Infer<typeof contractPermissionSchema>;
export const contractPermissionSchema = object({
  workTypeId: int({ min: 1 }),
  isAllowed: bool(),
});
