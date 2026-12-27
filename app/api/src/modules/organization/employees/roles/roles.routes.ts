import * as service from './roles.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';


export async function setAccountRoles(req: Request, res: Response) {
  res.json(await service.setAccountRoles(currentUser(req), idParam(req, 'userId'), req.body));
}

export async function listRoles(_req: Request, res: Response) {
  res.json(await service.listRoles());
}