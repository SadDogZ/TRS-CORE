import { 
    object, 
    int,
    text,
    type Infer } from "@app/shared";
import { dateValue } from "../../shared/constants.js";


export type AddendumInput = Infer<typeof addendumSchema>;

export const addendumSchema = object(
  {
    statusId: int({ min: 1 }),
    number: text({ max: 100 }),
    startsAt: dateValue,
    endsAt: dateValue,
    description: text({ max: 10000 }),
  },
  (value) => (value.endsAt < value.startsAt ? ['endsAt', 'Дата окончания раньше даты начала'] : null),
);