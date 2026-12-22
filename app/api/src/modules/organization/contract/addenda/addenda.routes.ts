import * as service from './addenda.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth';
import { idParam } from '../../../../core/validate';

export async function createAddendum(req: Request, res: Response) {
  res.status(201).json(await service.createAddendum(currentUser(req), idParam(req, 'contractId'), req.body));
}
