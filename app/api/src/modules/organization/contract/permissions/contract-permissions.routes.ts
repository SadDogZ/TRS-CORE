import * as service from './contract-permissions.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';

export async function setContractPermission(req: Request, res: Response) {
  res.json(
    await service.setContractPermission(
      currentUser(req),
      idParam(req, 'contractId'),
      req.body,
      req.params.addendumId ? idParam(req, 'addendumId') : undefined,
    ),
  );
}