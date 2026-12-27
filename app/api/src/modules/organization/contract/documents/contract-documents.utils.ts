import { Prisma, type User } from "@prisma/client";
import type { ContractDocumentMime } from "../../shared/types.js";
import { badRequest,notFound } from "../../../../core/errors.js";
import { randomUUID } from "crypto";
import { PHOTO_MAX_BYTES } from "@app/shared";
import { prisma } from "../../../../core/db.js";
import { audit } from "../../../../core/audit.js";
import { CONTRACT_DOCUMENT_EXTENSIONS, contractDocumentPath } from "../../shared/constants.js";
import { assertBaseAccess } from "../../shared/access/base-access.js";
import { mkdir, rm, writeFile  } from "fs/promises";
import { config } from "../../../../core/config.js";
import { fileURLToPath } from 'node:url';

/**
 * Определяет MIME-тип документа по сигнатуре содержимого файла, а не только по расширению имени; неподдерживаемый формат возвращает null.
 */
function detectContractDocumentType(buffer: Buffer): ContractDocumentMime | null {
  if (buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) return 'image/jpeg';
  if (buffer.length >= 8 && buffer.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]))) return 'image/png';
  if (buffer.length >= 12 && buffer.toString('ascii', 0, 4) === 'RIFF' && buffer.toString('ascii', 8, 12) === 'WEBP') return 'image/webp';
  if (buffer.length >= 5 && buffer.toString('ascii', 0, 5) === '%PDF-') return 'application/pdf';
  return null;
}

/**
 * Очищает имя файла от управляющих символов и путей, ограничивает длину и проверяет, что имя не пустое.
 */
function contractDocumentName(name: string) {
  const cleaned = name.replace(/[\u0000-\u001f\u007f]/g, '').split(/[\\/]/).pop()?.trim() ?? '';
  const normalized = Array.from(cleaned).slice(0, 255).join('');
  if (!normalized) throw badRequest('Укажите имя файла');
  return normalized;
}
/**
 * Возвращает список файлов договора после проверки существования договора и доступа пользователя к его БПО.
 */
export async function listContractDocuments(actor: User, contractId: number) {
  const contract = await prisma.contract.findUnique({ where: { id: contractId }, select: { baseId: true } });
  if (!contract) throw notFound('Договор не найден');
  await assertBaseAccess(prisma, actor, contract.baseId);
  return prisma.contractDocument.findMany({
    where: { contractId },
    select: { id: true, name: true, mime: true, createdAt: true, createdBy: { select: { id: true, fullName: true } } },
    orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
  });
}
/**
 * Проверяет размер и фактический формат загружаемого файла, очищает имя и сохраняет документ, связанный с договором.
 */
export async function uploadContractDocument(actor: User, contractId: number, originalName: string, body: unknown) {
  if (!Buffer.isBuffer(body) || body.length === 0) throw badRequest('Файл не передан');
  if (body.length > PHOTO_MAX_BYTES) throw badRequest('Размер файла не должен превышать 5 МБ');
  const mime = detectContractDocumentType(body);
  if (!mime) throw badRequest('Поддерживаются файлы JPG, PNG, WebP или PDF');
  const name = contractDocumentName(originalName);
  const storedFile = `${contractId}-${randomUUID()}.${CONTRACT_DOCUMENT_EXTENSIONS[mime]}`;
  let fileCreated = false;
  try {
    return await prisma.$transaction(async (tx) => {
      const contract = await tx.contract.findUnique({ where: { id: contractId }, select: { baseId: true } });
      if (!contract) throw notFound('Договор не найден');
      await assertBaseAccess(tx, actor, contract.baseId);
      await mkdir(fileURLToPath(config.uploadsDir), { recursive: true });
      await writeFile(contractDocumentPath(storedFile), body);
      fileCreated = true;
      const document = await tx.contractDocument.create({
        data: { contractId, name, storedFile, mime, createdById: actor.id },
        select: { id: true, name: true, mime: true, createdAt: true },
      });
      await audit(tx, {
        actorId: actor.id,
        action: 'organization.contract.document.upload',
        entityType: 'ContractDocument',
        entityId: document.id,
        diff: { name: { from: null, to: name }, mime: { from: null, to: mime } },
      });
      return document;
    }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  } catch (error) {
    if (fileCreated) await rm(contractDocumentPath(storedFile), { force: true });
    throw error;
  }
}
/**
 * Находит документ внутри указанного договора, проверяет доступ к БПО и возвращает данные документа.
 */
export async function getContractDocument(actor: User, contractId: number, documentId: number) {
  const document = await prisma.contractDocument.findFirst({
    where: { id: documentId, contractId },
    include: { contract: { select: { baseId: true } } },
  });
  if (!document) throw notFound('Документ договора не найден');
  await assertBaseAccess(prisma, actor, document.contract.baseId);
  return { path: contractDocumentPath(document.storedFile), mime: document.mime, name: document.name };
}

/**
 * Удаляет документ договора после проверки его принадлежности договору и прав пользователя; удаление выполняется безопасно через транзакцию.
 */
export async function deleteContractDocument(actor: User, contractId: number, documentId: number) {
  const document = await prisma.$transaction(async (tx) => {
    const existing = await tx.contractDocument.findFirst({
      where: { id: documentId, contractId },
      include: { contract: { select: { baseId: true } } },
    });
    if (!existing) throw notFound('Документ договора не найден');
    await assertBaseAccess(tx, actor, existing.contract.baseId);
    await tx.contractDocument.delete({ where: { id: documentId } });
    await audit(tx, {
      actorId: actor.id,
      action: 'organization.contract.document.delete',
      entityType: 'ContractDocument',
      entityId: documentId,
      diff: { name: { from: existing.name, to: null }, mime: { from: existing.mime, to: null } },
    });
    return existing;
  }, { isolationLevel: Prisma.TransactionIsolationLevel.Serializable });
  await rm(contractDocumentPath(document.storedFile), { force: true });
}
