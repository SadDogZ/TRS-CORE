import * as service from './employees.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';
import { idParam } from '../../../core/validate.js';

export async function listEmployees(req: Request, res: Response) {
  res.json(await service.listEmployees(currentUser(req)));
}
export async function updateEmployeeProfile(req: Request, res: Response) {
  res.json(await service.updateEmployeeProfile(currentUser(req), idParam(req, 'employeeId'), req.body));
}

export async function getEmployee(req: Request, res: Response) {
  res.json(await service.getEmployee(currentUser(req), idParam(req, 'userId')));
}