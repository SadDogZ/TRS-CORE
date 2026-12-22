import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth';
import { idParam } from '../../../core/validate';
import * as service from './base.service'

export async function listBases(req: Request, res: Response) {
  res.json(await service.listBases(currentUser(req)));
}

export async function createBase(req: Request, res: Response) {
  res.status(201).json(await service.createBase(currentUser(req), req.body));
}

export async function updateBase(req: Request, res: Response) {
  res.json(await service.updateBase(currentUser(req), idParam(req, 'baseId'), req.body));
}
