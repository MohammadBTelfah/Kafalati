import { Router, type RequestHandler } from 'express';
import type { RateLimiters } from '../../http/rate-limit.js';
import { createAuthController } from './auth.controller.js';
import type { AuthService } from './auth.service.js';

export function authRouter(
  service: AuthService,
  requireAuth: RequestHandler,
  limits: RateLimiters,
): Router {
  const controller = createAuthController(service);
  const router = Router();
  router.use((_req, res, next) => {
    res.set('Cache-Control', 'no-store');
    next();
  });
  router.post('/register', limits.register, controller.register);
  router.post('/login', limits.login, controller.login);
  router.post('/refresh', limits.refresh, controller.refresh);
  router.post('/logout', controller.logout);
  router.post('/password', requireAuth, limits.password, controller.changePassword);
  return router;
}
