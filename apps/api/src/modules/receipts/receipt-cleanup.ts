import type { Logger } from 'pino';
import { ProductModel } from '../products/product.model.js';
import { ReceiptImageModel } from './receipt-image.model.js';
import type { ReceiptStorage } from './receipt-storage.js';

const DAY = 24 * 60 * 60_000;
const HOUR = 60 * 60_000;
const BATCH = 100;

/** Time to attach an upload, undo a deletion, or settle a conflict about an image. */
export const GRACE = 7 * DAY;

/** Deletes images that no product has used for a week. Returns how many were deleted. */
export async function deleteUnusedImages(storage: ReceiptStorage, now = Date.now()) {
  const due = await ReceiptImageModel.find({ checkAt: { $lte: now } })
    .sort({ checkAt: 1 })
    .limit(BATCH)
    .lean();
  let deleted = 0;
  for (const { _id, userId } of due) {
    const used = await ProductModel.exists({
      userId,
      receiptImageKey: _id,
      $or: [{ deletedAt: null }, { deletedAt: { $gt: new Date(now - GRACE) } }],
    });
    if (used) {
      await ReceiptImageModel.updateOne({ _id }, { checkAt: new Date(now + GRACE) });
    } else {
      await storage.remove(_id);
      await ReceiptImageModel.deleteOne({ _id });
      deleted++;
    }
  }
  return deleted;
}

/** Safe with several API instances: deleting an image twice does no harm. */
export function startImageCleanup(storage: ReceiptStorage, logger: Logger): () => void {
  const timer = setInterval(() => {
    deleteUnusedImages(storage).catch((error: unknown) => {
      logger.error({ err: error }, 'Unused images were not deleted');
    });
  }, HOUR);
  timer.unref();
  return () => {
    clearInterval(timer);
  };
}
