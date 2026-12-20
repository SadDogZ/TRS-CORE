import { Router } from 'express';
import { overviewQuerySchema } from '@app/shared';
import { currentUser, requireSystemRole } from '../../core/auth.js';
import { asyncHandler as h } from '../../core/asyncHandler.js';
import { signedIn, type AppModule } from '../../core/module.js';
import { validQuery, validate } from '../../core/validate.js';
import { getDashboard } from '../dashboard/dashboard.service.js';
import { getOverview } from '../overview/overview.service.js';
import { listEmployees } from '../organization/employees/employees.service.js';
import { listWorkspaceContracts } from '../organization/contract/contract.service.js';

const personnel = Router();
personnel.use(...signedIn);
personnel.get('/', h(async (req, res) => res.json(await listEmployees(currentUser(req)))));

const contracts = Router();
contracts.use(...signedIn);
contracts.get('/', h(async (req, res) => {
  const includeArchived = req.query.includeArchived === 'true' || req.query.includeArchived === '1';
  res.json(await listWorkspaceContracts(currentUser(req), includeArchived));
}));

const dashboard = Router();
dashboard.use(...signedIn, requireSystemRole('ADMIN', 'MANAGER', 'COORDINATOR', 'SENIOR_MECHANIC'));
dashboard.get('/', h(async (req, res) => res.json(await getDashboard(currentUser(req)))));

const overview = Router();
overview.use(...signedIn, requireSystemRole('ADMIN', 'MANAGER', 'COORDINATOR', 'SENIOR_MECHANIC'));
overview.get('/', validate(overviewQuerySchema, 'query'), h(async (req, res) => res.json(await getOverview(currentUser(req), validQuery(req)))));

/** Операции текущего пользователя и его зоны доступа. Старые префиксы описаны в docs/api-workspace.md. */
export const workspaceModule: AppModule = {
  name: 'workspace',
  routes: [
    { path: '/api/me/personnel', router: personnel },
    { path: '/api/me/contracts', router: contracts },
    { path: '/api/me/dashboard', router: dashboard },
    { path: '/api/me/overview', router: overview },
  ],
};
