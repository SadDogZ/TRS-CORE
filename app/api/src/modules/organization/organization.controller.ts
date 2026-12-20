import type { Request, Response } from 'express';
import { badRequest } from '../../core/errors.js';
import { currentUser } from '../../core/auth.js';
import { idParam } from '../../core/validate.js';

import * as service from './organization.service.js';
import * as employeeService from './employees/employees.service.js';
import * as assignmentsService  from './employees/assignments/assignments.service.js';
import * as minesService from './field-structure/mines.service.js';
import * as customerSiteWorkService from './customers/site-works/customerSiteWork.service.js';
import * as contractService from './contract/contract.service.js';
import * as representativeService from './customers/representatives/representatives.service.js';
import * as objectCustomerService from "./customers/objects/object.service.js"
import * as customerService from './customers/customers.service.js'
import * as catalogService from './catalog/catalog.service.js'
import * as baseService from './base/base.service.js'
import * as contractDocumentService from './contract/documents/contract-documents.utils.js'
import * as roleService from './employees/roles/roles.service.js'
import * as authorizationService from './work-execution/authorization.service.js'



const categories = ['assignment', 'contract', 'addendum', 'work'] as const;

function categoryParam(req: Request) {
  const category = req.params.category;
  if (!categories.includes(category as (typeof categories)[number])) throw badRequest('Неизвестный справочник статусов');
  return category as (typeof categories)[number];
}

export async function listBases(req: Request, res: Response) {
  /* ---------- res.json(await service.listBases(currentUser(req))); ---------- */
}

export async function listEmployees(req: Request, res: Response) {
  res.json(await employeeService.listEmployees(currentUser(req)));
}

export async function listMines(req: Request, res: Response) {
  res.json(await minesService.listMines(currentUser(req)));
}

export async function listWells(req: Request, res: Response) {
  res.json(await minesService.listWells(currentUser(req), idParam(req, 'mineId')));
}

export async function listPads(req: Request, res: Response) {
  res.json(await minesService.listPads(currentUser(req), idParam(req, 'mineId')));
}

export async function createPad(req: Request, res: Response) {
  res.status(201).json(await minesService.createPad(currentUser(req), idParam(req, 'mineId'), req.body));
}

export async function updatePad(req: Request, res: Response) {
  res.json(await minesService.updatePad(currentUser(req), idParam(req, 'mineId'), idParam(req, 'padId'), req.body));
}

export async function setEmployeeManager(req: Request, res: Response) {
  res.json(await assignmentsService.setEmployeeManager(currentUser(req), idParam(req, 'employeeId'), req.body.managerId));
}

export async function listCustomerSiteWorksForWell(req: Request, res: Response) {
  res.json(await customerSiteWorkService.listCustomerSiteWorksForWell(currentUser(req), idParam(req, 'wellId')));
}

export async function listContracts(req: Request, res: Response) {
  const includeArchived = req.query.includeArchived === 'true' || req.query.includeArchived === '1';
  res.json(await contractService.listContracts(currentUser(req), idParam(req, 'baseId'), includeArchived));
}

export async function archiveContract(req: Request, res: Response) {
  res.json(await contractService.archiveContract(currentUser(req), idParam(req, 'contractId')));
}

export async function listCustomers(req: Request, res: Response) {
  res.json(await customerService.listCustomers(currentUser(req)));
}

export async function listCustomerDirectory(req: Request, res: Response) {
  const search = typeof req.query.search === 'string' ? req.query.search : undefined;
  res.json(await customerService.listCustomerDirectory(currentUser(req), search));
}

export async function getCustomerDetails(req: Request, res: Response) {
  res.json(await customerService.getCustomerDetails(currentUser(req), idParam(req, 'customerId')));
}

export async function listWorkTypes(req: Request, res: Response) {
  res.json(await catalogService.listWorkTypes(currentUser(req)));
}

export async function createBase(req: Request, res: Response) {
  res.status(201).json(await baseService.createBase(currentUser(req), req.body));
}

export async function updateBase(req: Request, res: Response) {
  res.json(await baseService.updateBase(currentUser(req), idParam(req, 'baseId'), req.body));
}

export async function createCustomer(req: Request, res: Response) {
  res.status(201).json(await customerService.createCustomer(currentUser(req), req.body));
}

export async function listAdminCustomers(_req: Request, res: Response) {
  res.json(await customerService.listAdminCustomers());
}

export async function updateCustomer(req: Request, res: Response) {
  res.json(await customerService.updateCustomer(currentUser(req), idParam(req, 'customerId'), req.body));
}

export async function createCustomerRepresentative(req: Request, res: Response) {
  res.status(201).json(await representativeService.createCustomerRepresentative(currentUser(req), idParam(req, 'customerId'), req.body));
}

export async function updateCustomerRepresentative(req: Request, res: Response) {
  res.json(await representativeService.updateCustomerRepresentative(currentUser(req), idParam(req, 'customerId'), idParam(req, 'representativeId'), req.body));
}

export async function createCustomerObject(req: Request, res: Response) {
  res.status(201).json(await objectCustomerService.createCustomerObject(currentUser(req), idParam(req, 'customerId'), req.body));
}

export async function updateCustomerObject(req: Request, res: Response) {
  res.json(await objectCustomerService.updateCustomerObject(currentUser(req), idParam(req, 'customerId'), idParam(req, 'objectId'), req.body));
}

export async function assignCustomerObjectCoordinator(req: Request, res: Response) {
  res.status(201).json(await objectCustomerService.assignCustomerObjectCoordinator(currentUser(req), idParam(req, 'objectId'), req.body));
}

export async function createContract(req: Request, res: Response) {
  res.status(201).json(await contractService.createContract(currentUser(req), idParam(req, 'baseId'), req.body));
}

export async function updateContract(req: Request, res: Response) {
  res.json(await contractService.updateContract(currentUser(req), idParam(req, 'contractId'), req.body));
}

export async function listContractDocuments(req: Request, res: Response) {
  res.json(await contractDocumentService.listContractDocuments(currentUser(req), idParam(req, 'contractId')));
}

export async function uploadContractDocument(req: Request, res: Response) {
  let fileName: string;
  try {
    fileName = decodeURIComponent(req.header('X-File-Name') ?? '');
  } catch {
    throw badRequest('Имя файла имеет неверный формат');
  }
  res.status(201).json(await contractDocumentService.uploadContractDocument(currentUser(req), idParam(req, 'contractId'), fileName, req.body));
}

export async function downloadContractDocument(req: Request, res: Response) {
  const document = await contractDocumentService.getContractDocument(currentUser(req), idParam(req, 'contractId'), idParam(req, 'documentId'));
  res.setHeader('Content-Type', document.mime);
  res.setHeader('Cache-Control', 'private, no-store');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Content-Disposition', `attachment; filename*=UTF-8''${encodeURIComponent(document.name)}`);
  res.sendFile(document.path);
}

export async function deleteContractDocument(req: Request, res: Response) {
  await contractDocumentService.deleteContractDocument(currentUser(req), idParam(req, 'contractId'), idParam(req, 'documentId'));
  res.status(204).end();
}

export async function createAddendum(req: Request, res: Response) {
  res.status(201).json(await service.createAddendum(currentUser(req), idParam(req, 'contractId'), req.body));
}

export async function createWorkType(req: Request, res: Response) {
  res.status(201).json(await service.createWorkType(currentUser(req), req.body));
}

export async function listAdminWorkTypes(_req: Request, res: Response) {
  res.json(await catalogService.listAdminWorkTypes());
}

export async function updateWorkType(req: Request, res: Response) {
  res.json(await catalogService.updateWorkType(currentUser(req), idParam(req, 'workTypeId'), req.body));
}

export async function setContractPermission(req: Request, res: Response) {
  res.json(await service.setContractPermission(currentUser(req), idParam(req, 'contractId'), req.body));
}

export async function setAddendumPermission(req: Request, res: Response) {
  res.json(
    await service.setContractPermission(
      currentUser(req),
      idParam(req, 'contractId'),
      req.body,
      idParam(req, 'addendumId'),
    ),
  );
}

export async function assignWellBasis(req: Request, res: Response) {
  res.status(201).json(await service.assignWellBasis(currentUser(req), idParam(req, 'wellId'), req.body));
}

export async function assignWellBases(req: Request, res: Response) {
  res.status(201).json(await service.assignWellBases(currentUser(req), req.body));
}

export async function recordWork(req: Request, res: Response) {
  res.status(201).json(await service.recordWork(currentUser(req), req.body));
}

export async function createMine(req: Request, res: Response) {
  res.status(201).json(await minesService.createMine(currentUser(req), idParam(req, 'baseId'), req.body));
}

export async function createWell(req: Request, res: Response) {
  res.status(201).json(await minesService.createWell(currentUser(req), idParam(req, 'mineId'), req.body));
}

export async function updateEmployeeProfile(req: Request, res: Response) {
  res.json(await employeeService.updateEmployeeProfile(currentUser(req), idParam(req, 'employeeId'), req.body));
}

export async function listStatuses(req: Request, res: Response) {
  res.json(await catalogService.listStatuses(categoryParam(req)));
}

export async function createStatus(req: Request, res: Response) {
  res.status(201).json(await catalogService.createStatus(currentUser(req), req.body));
}

export async function updateStatus(req: Request, res: Response) {
  res.json(await catalogService.updateStatus(currentUser(req), categoryParam(req), idParam(req), req.body));
}
export async function setAccountRoles(req: Request, res: Response) {
  res.json(await roleService.setAccountRoles(currentUser(req), idParam(req, 'userId'), req.body));
}

export async function assignEmployee(req: Request, res: Response) {
  res.status(201).json(await assignmentsService.assignEmployee(currentUser(req), idParam(req, 'employeeId'), req.body));
}

export async function assignMineCoordinator(req: Request, res: Response) {
  res.status(201).json(await minesService.assignMineCoordinator(currentUser(req), idParam(req, 'mineId'), req.body));
}

export async function authorizeWork(req: Request, res: Response) {
  res.json(await authorizationService.authorizeWork(currentUser(req), req.body));
}

export async function getEmployee(req: Request, res: Response) {
  res.json(await employeeService.getEmployee(currentUser(req), idParam(req, 'userId')));
}

export async function employeeHistory(req: Request, res: Response) {
  res.json(await service.employeeHistory(currentUser(req), idParam(req, 'employeeId')));
}

export async function listRoles(_req: Request, res: Response) {
  res.json(await service.listRoles());
}

export async function listPositions(_req: Request, res: Response) {
  res.json(await service.listPositions());
}
