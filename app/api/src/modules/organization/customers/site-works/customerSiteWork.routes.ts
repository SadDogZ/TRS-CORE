import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';
import type { Request, Response } from 'express';
import * as service from './customerSiteWork.service.js';

export async function optionsForm(req: Request, res: Response) {
  res.json(await service.options(currentUser(req)));
}

export async function teamsList(req: Request, res: Response) {
  res.json(await service.team(currentUser(req)));
}

export async function listCurrentJobs(req: Request, res: Response) {
  res.json(await service.list(currentUser(req)));
}

export async function listExecutionsJobs(req: Request, res: Response) {
  res.json(await service.listExecutions(currentUser(req), idParam(req, 'id')));
}

export async function createCustomerJob(req: Request, res: Response) {
  res.status(201).json(await service.create(currentUser(req), req.body));
}

export async function listCustomerSiteWorksForWell(req: Request, res: Response) {
  res.json(await service.listCustomerSiteWorksForWell(currentUser(req), idParam(req, 'wellId')));
}
