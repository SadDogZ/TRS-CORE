import * as service from './well-contract-basis.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';


export async function assignWellBasis(req: Request, res: Response) {
  res.status(201).json(await service.assignWellBasis(currentUser(req), idParam(req, 'wellId'), req.body));
}

export async function assignWellBases(req: Request, res: Response) {
  res.status(201).json(await service.assignWellBases(currentUser(req), req.body));
}
