import { type PrismaClient, } from '@prisma/client';
import type { Tx } from '../../../core/db.js';
import type { StatusCatalogInput } from '../catalog/catalog.schemas.js';
import type { PHOTO_TYPES } from '@app/shared';


export type Database = Tx | PrismaClient;
export type StatusCategory = StatusCatalogInput['category'];
export type ContractDocumentMime = (typeof PHOTO_TYPES)[number];
