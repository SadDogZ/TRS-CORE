import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';
import { idParam } from '../../../core/validate.js';
import * as service from './catalog.service'
import { categories } from '../shared/constants.js';
import { badRequest } from '../../../core/errors.js';


function categoryParam(req: Request) {
  const category = req.params.category;
  if (!categories.includes(category as (typeof categories)[number])) throw badRequest('Неизвестный справочник статусов');
  return category as (typeof categories)[number];
}

export async function listWorkTypes(req: Request, res: Response) {
  res.json(await service.listWorkTypes(currentUser(req)));
}
export async function listAdminWorkTypes(_req: Request, res: Response) {
  res.json(await service.listAdminWorkTypes());
}

export async function updateWorkType(req: Request, res: Response) {
  res.json(await service.updateWorkType(currentUser(req), idParam(req, 'workTypeId'), req.body));
}
export async function listStatuses(req: Request, res: Response) {
  res.json(await service.listStatuses(categoryParam(req)));
}

export async function createStatus(req: Request, res: Response) {
  res.status(201).json(await service.createStatus(currentUser(req), req.body));
}

export async function updateStatus(req: Request, res: Response) {
  res.json(await service.updateStatus(currentUser(req), categoryParam(req), idParam(req), req.body));
}

export async function createWorkType(req: Request, res: Response) {
  res.status(201).json(await service.createWorkType(currentUser(req), req.body));
}