import { Router } from 'express';
import { currentUser } from '../../../../core/auth.js';
import { asyncHandler as h } from '../../../../core/asyncHandler.js';
import { signedIn } from '../../../../core/module.js';
import { idParam, validate } from '../../../../core/validate.js';

import { customerSiteWorkSchema } from './customerSiteWork.schema.js';
import * as service from './customerSiteWork.service.js';

const router = Router();

router.use(...signedIn);

// Данные для заполнения формы
router.get('/options', h(async (req, res) => {
  res.json(await service.options(currentUser(req)));
}));

// Состав команды
router.get('/team', h(async (req, res) => {
  res.json(await service.team(currentUser(req)));
}));

// Список работ заказчика
router.get('/', h(async (req, res) => {
  res.json(await service.list(currentUser(req)));
}));

// История выполненных работ
router.get('/:id/executions', h(async (req, res) => {
  res.json(await service.listExecutions(currentUser(req), idParam(req, 'id')));
}));

// Создание работы заказчика
router.post(
  '/',
  validate(customerSiteWorkSchema),
  h(async (req, res) => {
    res.status(201).json(await service.create(currentUser(req), req.body));
  }),
);


router.get(
  '/well/:wellId',
  h(async (req, res) => {
    res.json(
      await service.listCustomerSiteWorksForWell(
        currentUser(req),
        idParam(req, 'wellId'),
      ),
    );
  }),
);

export default router;