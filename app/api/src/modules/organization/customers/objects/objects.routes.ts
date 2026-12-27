import * as service from './objects.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';

export async function createCustomerObject(req: Request, res: Response) {
  res.status(201).json(await service.createCustomerObject(currentUser(req), idParam(req, 'customerId'), req.body));
}

export async function updateCustomerObject(req: Request, res: Response) {
  res.json(await service.updateCustomerObject(currentUser(req), idParam(req, 'customerId'), idParam(req, 'objectId'), req.body));
}

export async function assignCustomerObjectCoordinator(req: Request, res: Response) {
  res.status(201).json(await service.assignCustomerObjectCoordinator(currentUser(req), idParam(req, 'objectId'), req.body));
}

