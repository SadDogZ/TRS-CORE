import { Router, type Request, type Response } from 'express';
import { overviewQuerySchema } from '@app/shared';
import { asyncHandler as h } from '../../core/asyncHandler.js';
import { deprecateTo, signedIn, type AppModule } from '../../core/module.js';
import { currentUser, requireSystemRole } from '../../core/auth.js';
import { validQuery, validate } from '../../core/validate.js';
import { getOverview } from './overview.service.js';

/** «Общие сведения»: сотрудники × удостоверения со сроками. */
const router = Router();
router.use(...signedIn, requireSystemRole('ADMIN', 'MANAGER', 'COORDINATOR', 'SENIOR_MECHANIC'));
router.use(deprecateTo('/api/me/overview'));
router.get(
  '/',
  validate(overviewQuerySchema, 'query'),
  h(async (req: Request, res: Response) => {
    res.json(await getOverview(currentUser(req), validQuery(req)));
  }),
);

export const overviewModule: AppModule = {
  name: 'overview',
  routes: [{ path: '/api/admin/overview', router }],
};
