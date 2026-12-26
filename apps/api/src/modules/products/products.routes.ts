import { Router, type RequestHandler } from 'express';
import * as controller from './products.controller.js';

export function productsRouter(requireAuth: RequestHandler): Router {
  const router = Router();
  router.use(requireAuth);
  router.get('/', controller.list);
  router.post('/', controller.create);
  router.get('/:id', controller.get);
  router.patch('/:id', controller.update);
  router.delete('/:id', controller.remove);
  return router;
}
