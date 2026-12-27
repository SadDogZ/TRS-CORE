import * as service from './contract.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';
import { idParam } from '../../../core/validate.js';

export async function listContracts(req: Request, res: Response) {
  const includeArchived = req.query.includeArchived === 'true' || req.query.includeArchived === '1';
  res.json(await service.listContracts(currentUser(req), idParam(req, 'baseId'), includeArchived));
}

export async function archiveContract(req: Request, res: Response) {
  res.json(await service.archiveContract(currentUser(req), idParam(req, 'contractId')));
}

export async function createContract(req: Request, res: Response) {
  res.status(201).json(await service.createContract(currentUser(req), idParam(req, 'baseId'), req.body));
}

export async function updateContract(req: Request, res: Response) {
  res.json(await service.updateContract(currentUser(req), idParam(req, 'contractId'), req.body));
}
