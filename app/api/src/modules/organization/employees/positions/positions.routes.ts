import * as service from './positions.service'
import type { Request, Response } from 'express';

export async function listPositions(_req: Request, res: Response) {
  res.json(await service.listPositions());
}
