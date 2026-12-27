import * as service from './contract-documents.utils'
import type { Request, Response } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { idParam } from '../../../../core/validate.js';
import { badRequest } from '../../../../core/errors.js';

export async function listContractDocuments(req: Request, res: Response) {
  res.json(await service.listContractDocuments(currentUser(req), idParam(req, 'contractId')));
}

export async function uploadContractDocument(req: Request, res: Response) {
  let fileName: string;
  try {
    fileName = decodeURIComponent(req.header('X-File-Name') ?? '');
  } catch {
    throw badRequest('Имя файла имеет неверный формат');
  }
  res.status(201).json(await service.uploadContractDocument(currentUser(req), idParam(req, 'contractId'), fileName, req.body));
}

export async function downloadContractDocument(req: Request, res: Response) {
  const document = await service.getContractDocument(currentUser(req), idParam(req, 'contractId'), idParam(req, 'documentId'));
  res.setHeader('Content-Type', document.mime);
  res.setHeader('Cache-Control', 'private, no-store');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Content-Disposition', `attachment; filename*=UTF-8''${encodeURIComponent(document.name)}`);
  res.sendFile(document.path);
}


export async function deleteContractDocument(req: Request, res: Response) {
  await service.deleteContractDocument(currentUser(req), idParam(req, 'contractId'), idParam(req, 'documentId'));
  res.status(204).end();
}