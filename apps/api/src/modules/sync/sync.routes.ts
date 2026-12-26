import { Router, type RequestHandler } from 'express';
import { authOf } from '../auth/require-auth.js';
import { pullQuerySchema, pushEnvelopeSchema } from './sync.schema.js';
import { pull, push } from './sync.service.js';

export function syncRouter(requireAuth: RequestHandler): Router {
  const router = Router();
  router.use(requireAuth);
  router.get('/', async (req, res) => {
    res.json(await pull(authOf(res).userId, pullQuerySchema.parse(req.query)));
  });
  router.post('/', async (req, res) => {
    const { operations } = pushEnvelopeSchema.parse(req.body);
    res.json({ results: await push(authOf(res).userId, operations) });
  });
  return router;
}
