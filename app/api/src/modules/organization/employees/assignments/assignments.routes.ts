import * as service from './assignments.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';

export async function setEmployeeManager(req: Request, res: Response) {
  res.json(await service.setEmployeeManager(currentUser(req), idParam(req, 'employeeId'), req.body.managerId));
}
export async function assignEmployee(req: Request, res: Response) {
  res.status(201).json(await service.assignEmployee(currentUser(req), idParam(req, 'employeeId'), req.body));
}
