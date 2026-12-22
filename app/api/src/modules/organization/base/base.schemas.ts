import { 
    text,
    object,
    optionalText,
    optional, 
    bool,
    type Infer } from "@app/shared";



export type BaseInput = Infer<typeof baseSchema>;
export type BaseUpdateInput = Infer<typeof baseUpdateSchema>;

export const baseSchema = object({
  name: text({ max: 150 }),
  code: optionalText(50),
});

export const baseUpdateSchema = object({
  name: text({ max: 150 }),
  code: optionalText(50),
  isActive: optional(bool()),
});