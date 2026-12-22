import * as service from './representatives.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth';
import { idParam } from '../../../../core/validate';


export async function createCustomerRepresentative(req: Request, res: Response) {
  res.status(201).json(await service.createCustomerRepresentative(currentUser(req), idParam(req, 'customerId'), req.body));
}

export async function updateCustomerRepresentative(req: Request, res: Response) {
  res.json(await service.updateCustomerRepresentative(currentUser(req), idParam(req, 'customerId'), idParam(req, 'representativeId'), req.body));
}
