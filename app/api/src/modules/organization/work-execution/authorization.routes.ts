import * as service from './authorization.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';

export async function authorizeWork(req: Request, res: Response) {
  res.json(await service.authorizeWork(currentUser(req), req.body));
}

export async function recordWork(req: Request, res: Response) {
  res.status(201).json(await service.recordWork(currentUser(req), req.body));
}


