
import {
  object,
  optionalText,
  text,
  type Infer,
} from '@app/shared';

export type CustomerInput = Infer<typeof customerSchema>;
export const customerSchema = object({
  name: text({ max: 200 }),
  code: optionalText(50),
  address: optionalText(300),
  comments: optionalText(10000),
});
