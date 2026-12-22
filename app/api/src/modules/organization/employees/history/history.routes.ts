import * as service from './history.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth';
import { idParam } from '../../../../core/validate';

export async function employeeHistory(req: Request, res: Response) {
  res.json(await service.employeeHistory(currentUser(req), idParam(req, 'employeeId')));
}
