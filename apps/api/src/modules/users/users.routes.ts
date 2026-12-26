import { Router, raw, type RequestHandler } from 'express';
import type { RateLimiters } from '../../http/rate-limit.js';
import type { ReceiptStorage } from '../receipts/receipt-storage.js';
import { PHOTO_MAX_BYTES, PHOTO_TYPES } from './photo.js';
import {
  deleteMe,
  deleteMyPhoto,
  getMe,
  getMyPhoto,
  patchMe,
  putMyPhoto,
} from './users.controller.js';

export function usersRouter(
  requireAuth: RequestHandler,
  limits: RateLimiters,
  receipts: ReceiptStorage | null,
): Router {
  const router = Router();
  router.get('/me', requireAuth, getMe);
  router.patch('/me', requireAuth, patchMe);
  router.delete('/me', requireAuth, deleteMe(receipts));
  router.get('/me/photo', requireAuth, getMyPhoto);
  router.delete('/me/photo', requireAuth, deleteMyPhoto);
  router.put(
    '/me/photo',
    requireAuth,
    limits.photo,
    raw({ type: PHOTO_TYPES, limit: PHOTO_MAX_BYTES }),
    putMyPhoto,
  );
  return router;
}
