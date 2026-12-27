import {
  int,
  object,
  text,
  type Infer,
} from '@app/shared';
import { dateValue } from '../shared/constants.js';


export const contractSchema = object(
  {
    customerId: int({ min: 1 }),
    statusId: int({ min: 1 }),
    number: text({ max: 100 }),
    startsAt: dateValue,
    endsAt: dateValue,
  },
  (value) => (value.endsAt < value.startsAt ? ['endsAt', 'Дата окончания раньше даты начала'] : null),
);

export const contractUpdateSchema = contractSchema;
export type ContractInput = Infer<typeof contractSchema>;
export type ContractUpdateInput = Infer<typeof contractUpdateSchema>;