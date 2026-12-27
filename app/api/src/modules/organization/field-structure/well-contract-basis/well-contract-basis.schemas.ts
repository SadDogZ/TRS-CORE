import {
  matches,
  object,
  optional,
  optionalId,
  type Infer,
} from '@app/shared';
import { dateValue } from '../../shared/constants.js';

export const wellContractBasisSchema = object(
  {
      contractId: optionalId(),
    addendumId: optionalId(),
    startsAt: dateValue,
    endsAt: optional(dateValue),
},
(value) => {
    if ((value.contractId == null) === (value.addendumId == null)) {
      return ['contractId', 'Укажите ровно одно основание: договор или допсоглашение'];
    }
    if (value.endsAt && value.endsAt < value.startsAt) return ['endsAt', 'Дата окончания раньше даты начала'];
    return null;
  },
);

export const bulkWellContractBasisSchema = object({
  wellIds: matches(
    (value): value is number[] =>
        Array.isArray(value) &&
      value.length > 0 &&
      value.every((id) => Number.isInteger(id) && id > 0) &&
      new Set(value).size === value.length,
    'Укажите непустой список уникальных идентификаторов скважин',
  ),
  basis: wellContractBasisSchema,
});

        
export type BulkWellContractBasisInput = Infer<typeof bulkWellContractBasisSchema>;
export type WellContractBasisInput = Infer<typeof wellContractBasisSchema>;