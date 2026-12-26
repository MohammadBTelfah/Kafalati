import { randomUUID } from 'node:crypto';
import { Router, type RequestHandler } from 'express';
import { AppError } from '../../http/errors.js';
import type { RateLimiters } from '../../http/rate-limit.js';
import { authOf } from '../auth/require-auth.js';
import { todayUtc } from '../products/calendar-date.js';
import { ProductModel } from '../products/product.model.js';
import type { OcrProvider } from './ocr.js';
import { parseReceipt } from './parse-receipt.js';
import { GRACE } from './receipt-cleanup.js';
import { ReceiptImageModel } from './receipt-image.model.js';
import { receiptPrefix, type ReceiptStorage } from './receipt-storage.js';
import { receiptBodySchema } from './receipts.schema.js';

const notFound = () => new AppError(404, 'NOT_FOUND', 'Image not found');

export interface Receipts {
  /** Null when no storage is configured. */
  storage: ReceiptStorage | null;
  ocr: OcrProvider;
}

export function receiptsRouter(
  requireAuth: RequestHandler,
  limits: RateLimiters,
  { storage, ocr }: Receipts,
): Router {
  const requireStorage = () => {
    if (storage) return storage;
    throw new AppError(503, 'STORAGE_UNAVAILABLE', 'Receipt images are not set up on this server');
  };

  /** The key contains its owner. Another user's image looks like one that does not exist. */
  const ownKey = (body: unknown, userId: string) => {
    const { imageKey } = receiptBodySchema.parse(body);
    if (imageKey.startsWith(receiptPrefix(userId))) return imageKey;
    throw notFound();
  };

  const router = Router();

  router.post('/uploads/sign', requireAuth, limits.upload, async (_req, res) => {
    const { userId } = authOf(res);
    const imageKey = receiptPrefix(userId) + randomUUID();
    const { url, fields, expiresAt } = requireStorage().signUpload(imageKey);
    await ReceiptImageModel.create({
      _id: imageKey,
      userId,
      checkAt: new Date(Date.now() + GRACE),
    });
    res.status(201).json({ imageKey, url, fields, expiresAt: expiresAt.toISOString() });
  });

  router.post('/receipts/link', requireAuth, limits.upload, async (req, res) => {
    const { userId } = authOf(res);
    const key = ownKey(req.body, userId);
    if (!(await ReceiptImageModel.exists({ _id: key, userId }))) throw notFound();
    const { url, expiresAt } = requireStorage().signRead(key);
    res.json({ url, expiresAt: expiresAt.toISOString() });
  });

  router.post('/receipts/scan', requireAuth, limits.scan, async (req, res) => {
    const images = requireStorage();
    const { userId } = authOf(res);
    const key = ownKey(req.body, userId);
    // Reading ends with deleting, so an image that a product uses must never get here.
    if (await ProductModel.exists({ userId, receiptImageKey: key })) throw notFound();
    let lines: string[];
    try {
      lines = await ocr.read(key);
    } finally {
      // This copy was only for reading. The product gets its own upload when it is saved.
      await ReceiptImageModel.deleteOne({ _id: key })
        .then(() => images.remove(key))
        .catch((error: unknown) => {
          req.log.error({ err: error }, 'A scanned image was not deleted');
        });
    }
    res.json({ sample: ocr.sample, fields: parseReceipt(lines, todayUtc()) });
  });

  return router;
}
