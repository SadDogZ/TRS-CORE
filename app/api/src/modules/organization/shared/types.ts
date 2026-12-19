import { type PrismaClient, } from '@prisma/client';
import type { Tx } from '../../../core/db.js';


export type Database = Tx | PrismaClient;