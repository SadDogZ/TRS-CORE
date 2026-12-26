import { Router, type Request, type Response } from 'express';
import { currentUser, requireSystemRole } from '../../core/auth.js';
import { asyncHandler as h } from '../../core/asyncHandler.js';
import { deprecateTo, signedIn, type AppModule } from '../../core/module.js';
import { getDashboard } from './dashboard.service.js';

/** Дашборд администратора: счётчики по статусам, ближайшие истечения, последние изменения. */
const router = Router();
router.use(...signedIn, requireSystemRole('ADMIN', 'MANAGER', 'COORDINATOR', 'SENIOR_MECHANIC'));
router.use(deprecateTo('/api/me/dashboard'));
router.get(
  '/',
  h(async (req: Request, res: Response) => {
    res.json(await getDashboard(currentUser(req)));
  }),
);

export const dashboardModule: AppModule = {
  name: 'dashboard',
  routes: [{ path: '/api/admin/dashboard', router }],
};
