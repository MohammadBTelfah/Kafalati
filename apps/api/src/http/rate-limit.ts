import type { Request, Response } from 'express';
import { rateLimit } from 'express-rate-limit';
import { authOf } from '../modules/auth/require-auth.js';
import { AppError } from './errors.js';

const MINUTE = 60_000;

type KeyGenerator = (req: Request, res: Response) => string;

/** For routes behind `requireAuth`, where each user has a limit of their own. */
const byUser: KeyGenerator = (_req, res) => authOf(res).userId;

function limiter(windowMs: number, limit: number, keyGenerator?: KeyGenerator) {
  return rateLimit({
    windowMs,
    limit,
    ...(keyGenerator && { keyGenerator }),
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    handler: (_req, _res, next) => {
      next(new AppError(429, 'RATE_LIMITED', 'Too many requests, try again later'));
    },
  });
}

/** Counters live in memory, so each app instance gets its own set. */
export function createRateLimiters() {
  return {
    global: limiter(15 * MINUTE, 600),
    login: limiter(15 * MINUTE, 10),
    // Stops guessing the current password on an unlocked phone.
    password: limiter(15 * MINUTE, 10, byUser),
    register: limiter(60 * MINUTE, 10),
    refresh: limiter(15 * MINUTE, 60),
    photo: limiter(15 * MINUTE, 20),
    upload: limiter(60 * MINUTE, 60, byUser),
    // Every scan costs money.
    scan: limiter(60 * MINUTE, 20, byUser),
  };
}

export type RateLimiters = ReturnType<typeof createRateLimiters>;
