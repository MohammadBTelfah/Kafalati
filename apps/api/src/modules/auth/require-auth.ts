import type { RequestHandler, Response } from 'express';
import { unauthorized } from '../../http/errors.js';
import type { AuthService } from './auth.service.js';
import type { TokenClaims } from './tokens.js';

export function createRequireAuth(authService: AuthService): RequestHandler {
  return async (req, res, next) => {
    const token = /^Bearer (\S+)$/i.exec(req.get('authorization') ?? '')?.[1];
    const claims = token ? await authService.authenticate(token) : null;
    if (!claims) throw unauthorized('UNAUTHENTICATED', 'Sign in to continue');
    res.locals.auth = claims;
    next();
  };
}

/** The signed-in user. Only valid in handlers mounted behind requireAuth. */
export function authOf(res: Response): TokenClaims {
  const auth = res.locals.auth as TokenClaims | undefined;
  if (!auth) throw new Error('Route is missing the requireAuth middleware');
  return auth;
}
