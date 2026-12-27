import * as service from './customers.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';
import { idParam } from '../../../core/validate.js';

export async function listCustomers(req: Request, res: Response) {
  res.json(await service.listCustomers(currentUser(req)));
}

export async function listCustomerDirectory(req: Request, res: Response) {
  const search = typeof req.query.search === 'string' ? req.query.search : undefined;
  res.json(await service.listCustomerDirectory(currentUser(req), search));
}

export async function getCustomerDetails(req: Request, res: Response) {
  res.json(await service.getCustomerDetails(currentUser(req), idParam(req, 'customerId')));
}


export async function createCustomer(req: Request, res: Response) {
  res.status(201).json(await service.createCustomer(currentUser(req), req.body));
}

export async function listAdminCustomers(_req: Request, res: Response) {
  res.json(await service.listAdminCustomers());
}

export async function updateCustomer(req: Request, res: Response) {
  res.json(await service.updateCustomer(currentUser(req), idParam(req, 'customerId'), req.body));
}

