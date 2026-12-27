import * as service from './mines.service'
import type { Request, Response } from 'express';
import { currentUser } from '../../../core/auth.js';
import { idParam } from '../../../core/validate.js';

export async function listMines(req: Request, res: Response) {
  res.json(await service.listMines(currentUser(req)));
}

export async function listWells(req: Request, res: Response) {
  res.json(await service.listWells(currentUser(req), idParam(req, 'mineId')));
}

export async function listPads(req: Request, res: Response) {
  res.json(await service.listPads(currentUser(req), idParam(req, 'mineId')));
}

export async function createPad(req: Request, res: Response) {
  res.status(201).json(await service.createPad(currentUser(req), idParam(req, 'mineId'), req.body));
}

export async function updatePad(req: Request, res: Response) {
  res.json(await service.updatePad(currentUser(req), idParam(req, 'mineId'), idParam(req, 'padId'), req.body));
}

export async function createMine(req: Request, res: Response) {
  res.status(201).json(await service.createMine(currentUser(req), idParam(req, 'baseId'), req.body));
}

export async function createWell(req: Request, res: Response) {
  res.status(201).json(await service.createWell(currentUser(req), idParam(req, 'mineId'), req.body));
}

export async function assignMineCoordinator(req: Request, res: Response) {
  res.status(201).json(await service.assignMineCoordinator(currentUser(req), idParam(req, 'mineId'), req.body));
}
