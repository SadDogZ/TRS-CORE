import { Router } from 'express';
import express from 'express';
import { PHOTO_MAX_BYTES, updateUserSchema } from '@app/shared';
import { adminOnly, deprecateTo, signedIn, type AppModule } from '../../core/module.js';
import { asyncHandler as h } from '../../core/asyncHandler.js';
import {accountRolesSchema} from './employees/roles/roles.schemas.js'
import { validate } from '../../core/validate.js';
import * as usersController from '../users/users.controller.js';
import { mineCoordinatorSchema, mineSchema, padSchema, padUpdateSchema, wellSchema } from './field-structure/mine.schemas.js';
import { employeeProfileSchema } from './employees/employees.schemas.js';
import { assignmentSchema ,employeeManagerSchema} from './employees/assignments/assignments.schemas.js';
import { customerSchema } from './customers/customers.schemas.js';
import { customerObjectCoordinatorAssignmentSchema, customerObjectSchema, customerRepresentativeSchema, customerUpdateSchema } from './customers/objects/object.schemas.js';
import { contractSchema, contractUpdateSchema } from './contract/contract.schemas.js';
import { addendumSchema } from './contract/addenda/addenda.schemas.js';
import { bulkWellContractBasisSchema, wellContractBasisSchema } from './field-structure/well-contract-basis/well-contract-basis.schemas.js';
import { baseSchema, baseUpdateSchema } from './base/base.schemas.js';
import { statusCatalogSchema, statusCatalogUpdateSchema, workTypeSchema, workTypeUpdateSchema } from './catalog/catalog.schemas.js';
import { personnelCreateSchema } from '../users/users.schemas.js';
import { customerSiteWorkSchema } from './customers/site-works/customerSiteWork.schema.js';
import { contractPermissionSchema } from './contract/permissions/contract-permissions.schemas.js';
import { workAuthorizationSchema, workExecutionSchema } from './work-execution/authorization.schemas.js';

// import * as controller from './organization.controller.js';
import * as employeesController from './employees/employees.routes.js'
import * as assignmentsController from './employees/assignments/assignments.routes.js'

import * as historysController from './employees/history/history.routes.js'
import * as basesController from './base/base.router.js'
import * as catalogsController from './catalog/catalog.routes.js'
import * as minesController from './field-structure/mine.routes.js'
import * as objectsController from './customers/objects/objects.routes.js'
import * as customersSiteWorkControllerr from './customers/site-works/customerSiteWork.routes.js'
import * as customersController from './customers/customers.routes.js'
import * as contractsController from './contract/contract.routes.js'
import * as wellCotractController from './field-structure/well-contract-basis/well-contract-basis.routes.js'
import * as positionsController from './employees/positions/positions.routes.js'
import * as rolesController from './employees/roles/roles.routes.js'
import * as authorizationsController from './work-execution/authorization.routes.js'
import * as representativesController from './customers/representatives/representatives.routes.js'
import * as contractDocumentController from './contract/documents/contract-documents.routes.js'
import * as addendaController from './contract/addenda/addenda.routes.js'
import * as contractPermissionRoutes from './contract/permissions/contract-permissions.routes.js';



const deprecatePersonnel = deprecateTo('/api/me/personnel');

const organization = Router();
organization.use(...signedIn);
organization.get('/bases', h(basesController.listBases));

organization.get('/employees', deprecatePersonnel, h(employeesController.listEmployees));
organization.get('/users/:userId/employee', h(employeesController.getEmployee));
organization.patch('/employees/:employeeId/profile', ...adminOnly, validate(employeeProfileSchema), h(employeesController.updateEmployeeProfile));

organization.post('/employees/:employeeId/assignments', validate(assignmentSchema), h(assignmentsController.assignEmployee));

organization.post('/mines/:mineId/coordinator', validate(mineCoordinatorSchema), h(minesController.assignMineCoordinator));
organization.get('/mines', h(minesController.listMines));
organization.get('/mines/:mineId/wells', h(minesController.listWells));
organization.get('/mines/:mineId/pads', h(minesController.listPads));
organization.post('/mines/:mineId/pads', validate(padSchema), h(minesController.createPad));
organization.patch('/mines/:mineId/pads/:padId', validate(padUpdateSchema), h(minesController.updatePad));
organization.post('/bases/:baseId/mines', validate(mineSchema), h(minesController.createMine));
organization.post('/mines/:mineId/wells', validate(wellSchema), h(minesController.createWell));

organization.get('/wells/:wellId/customer-site-works', h(customersSiteWorkControllerr.listCustomerSiteWorksForWell));
organization.get('/customer-site-works/options', h(customersSiteWorkControllerr.optionsForm));
organization.get('/customer-site-works/team', h(customersSiteWorkControllerr.teamsList));
organization.get('/customer-site-works/:id/executions', h(customersSiteWorkControllerr.listExecutionsJobs));
organization.get('/customer-site-works', h(customersSiteWorkControllerr.listCurrentJobs));
organization.post('/customer-site-works', validate(customerSiteWorkSchema), h(customersSiteWorkControllerr.createCustomerJob));



organization.get('/bases/:baseId/contracts', h(contractsController.listContracts));

organization.get('/customers', h(customersController.listCustomers));
organization.get('/customers/directory', h(customersController.listCustomerDirectory));
organization.get('/customers/:customerId/details', h(customersController.getCustomerDetails));

organization.get('/work-types', h(catalogsController.listWorkTypes));
organization.get('/statuses/:category', h(catalogsController.listStatuses));

organization.get('/positions', h(positionsController.listPositions));
organization.get('/roles', h(rolesController.listRoles));

organization.get('/employees/:employeeId/history', h(historysController.employeeHistory));

organization.post('/work/authorize', validate(workAuthorizationSchema), h(authorizationsController.authorizeWork));
organization.post('/work', validate(workExecutionSchema), h(authorizationsController.recordWork));

organization.post('/customers', validate(customerSchema), h(customersController.createCustomer));
organization.patch('/customers/:customerId', validate(customerUpdateSchema), h(customersController.updateCustomer));

organization.post('/customers/:customerId/representatives', validate(customerRepresentativeSchema), h(representativesController.createCustomerRepresentative));
organization.patch('/customers/:customerId/representatives/:representativeId', validate(customerRepresentativeSchema), h(representativesController.updateCustomerRepresentative));

organization.post('/customers/:customerId/objects', validate(customerObjectSchema), h(objectsController.createCustomerObject));
organization.patch('/customers/:customerId/objects/:objectId', validate(customerObjectSchema), h(objectsController.updateCustomerObject));
organization.post('/customer-objects/:objectId/coordinator-assignments', validate(customerObjectCoordinatorAssignmentSchema), h(objectsController.assignCustomerObjectCoordinator));

organization.post('/bases/:baseId/contracts', validate(contractSchema), h(contractsController.createContract));
organization.patch('/contracts/:contractId', validate(contractUpdateSchema), h(contractsController.updateContract));
organization.post('/contracts/:contractId/archive', h(contractsController.archiveContract));

organization.get('/contracts/:contractId/documents', h(contractDocumentController.listContractDocuments));
organization.put('/contracts/:contractId/documents', express.raw({ type: () => true, limit: PHOTO_MAX_BYTES }), h(contractDocumentController.uploadContractDocument));
organization.get('/contracts/:contractId/documents/:documentId', h(contractDocumentController.downloadContractDocument));
organization.delete('/contracts/:contractId/documents/:documentId', h(contractDocumentController.deleteContractDocument));

organization.post('/contracts/:contractId/addenda', validate(addendumSchema), h(addendaController.createAddendum));
organization.put('/contracts/:contractId/work-permissions', validate(contractPermissionSchema), h(contractPermissionRoutes.setContractPermission));
organization.put('/contracts/:contractId/addenda/:addendumId/work-permissions', validate(contractPermissionSchema), h(contractPermissionRoutes.setContractPermission));



organization.get('/employees/:employeeId/account', h(usersController.getScopedAccount));
organization.patch('/employees/:employeeId/account', ...adminOnly, validate(updateUserSchema), h(usersController.updateScopedAccount));
organization.post('/employees/personnel', ...adminOnly, validate(personnelCreateSchema), h(usersController.createPersonnelScoped));

organization.patch('/employees/:employeeId/manager', validate(employeeManagerSchema), h(assignmentsController.setEmployeeManager));


organization.post('/contract-bases/bulk', validate(bulkWellContractBasisSchema), h(wellCotractController.assignWellBases));
organization.post('/wells/:wellId/contract-bases', validate(wellContractBasisSchema), h(wellCotractController.assignWellBasis));

const admin = Router();
admin.use(...adminOnly);
admin.get('/roles', h(rolesController.listRoles));
admin.get('/employees', deprecatePersonnel, h(employeesController.listEmployees));
admin.post('/bases', validate(baseSchema), h(basesController.createBase));
admin.patch('/bases/:baseId', validate(baseUpdateSchema), h(basesController.updateBase));
admin.get('/customers', h(customersController.listAdminCustomers));
admin.patch('/customers/:customerId', validate(customerUpdateSchema), h(customersController.updateCustomer));
admin.get('/work-types', h(catalogsController.listAdminWorkTypes));
admin.patch('/work-types/:workTypeId', validate(workTypeUpdateSchema), h(catalogsController.updateWorkType));
admin.put('/users/:userId/roles', validate(accountRolesSchema), h(rolesController.setAccountRoles));
admin.post('/statuses', validate(statusCatalogSchema), h(catalogsController.createStatus));
admin.patch('/statuses/:category/:id', validate(statusCatalogUpdateSchema), h(catalogsController.updateStatus));
admin.post('/work-types', validate(workTypeSchema), h(catalogsController.createWorkType));

export const organizationModule: AppModule = {
  name: 'organization',
  routes: [
    { path: '/api/org', router: organization },
    { path: '/api/admin/org', router: admin },
  ],
};
