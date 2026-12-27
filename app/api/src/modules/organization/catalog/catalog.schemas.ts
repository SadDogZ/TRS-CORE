import { 
    object, 
    text,
    oneOf,
    optional,
    int,
    bool,
    type Infer } from "@app/shared";
import {code} from '../shared/constants.js'

export type StatusCatalogInput = Infer<typeof statusCatalogSchema>;
export type StatusCatalogUpdateInput = Infer<typeof statusCatalogUpdateSchema>;
export type WorkTypeUpdateInput = Infer<typeof workTypeUpdateSchema>;

export const statusCatalogSchema = object({
  category: oneOf(['assignment', 'contract', 'addendum', 'work'] as const),
  code,
  name: text({ max: 100 }),
  sortOrder: optional(int({ min: 0, max: 100000 })),
  allowsWork: optional(bool()),
});


export const statusCatalogUpdateSchema = object({
  name: optional(text({ max: 100 })),
  sortOrder: optional(int({ min: 0, max: 100000 })),
  isActive: optional(bool()),
  allowsWork: optional(bool()),
});

export const workTypeUpdateSchema = object({
  name: text({ max: 150 }),
  requiresContractPermission: bool(),
  isActive: bool(),
});

export const workTypeSchema = object({
  code,
  name: text({ max: 150 }),
  requiresContractPermission: bool(),
});
export type WorkTypeInput = Infer<typeof workTypeSchema>;