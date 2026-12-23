import * as service from './contract-permissions.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth';
import { idParam } from '../../../../core/validate';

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