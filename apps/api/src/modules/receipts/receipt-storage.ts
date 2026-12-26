import type { Cloudinary } from './cloudinary.js';

/** Private storage for receipt images. The app uploads to it directly with a signed form. */
export interface ReceiptStorage {
  signUpload(key: string): SignedUpload;
  /** A private link that stops working after a few minutes. */
  signRead(key: string): SignedLink;
  remove(key: string): Promise<void>;
  removeAllOf(userId: string): Promise<void>;
}

export interface SignedUpload {
  url: string;
  fields: Record<string, string>;
  expiresAt: Date;
}

export interface SignedLink {
  url: string;
  expiresAt: Date;
}

export const READ_MINUTES = 5;
export const UPLOAD_MINUTES = 10;
/** Cloudinary accepts a signature for one hour after its timestamp. */
const CLOUDINARY_MINUTES = 60;
const MINUTE = 60_000;

export const unixSeconds = (ms: number) => String(Math.floor(ms / 1000));
export const receiptPrefix = (userId: string) => `receipts/${userId}/`;

export function cloudinaryStorage(cloudinary: Cloudinary): ReceiptStorage {
  return {
    signUpload(key) {
      const now = Date.now();
      return {
        url: cloudinary.uploadUrl,
        fields: cloudinary.sign({
          public_id: key,
          // Not readable by anyone without a signed link.
          type: 'authenticated',
          allowed_formats: 'jpg,png,webp',
          // A link can be used once: it cannot replace an image that is already there.
          overwrite: 'false',
          format: 'jpg',
          // Limits the stored size, and removes the place and device saved in the photo.
          transformation: 'c_limit,fl_force_strip,h_2400,q_90,w_2400',
          // An earlier timestamp makes the signature end sooner than Cloudinary's hour.
          timestamp: unixSeconds(now - (CLOUDINARY_MINUTES - UPLOAD_MINUTES) * MINUTE),
        }),
        expiresAt: new Date(now + UPLOAD_MINUTES * MINUTE),
      };
    },

    signRead(key) {
      const now = Date.now();
      const expiresAt = new Date(now + READ_MINUTES * MINUTE);
      const query = new URLSearchParams(
        cloudinary.sign({
          public_id: key,
          type: 'authenticated',
          format: 'jpg',
          expires_at: unixSeconds(expiresAt.getTime()),
          timestamp: unixSeconds(now),
        }),
      );
      return { url: `${cloudinary.downloadUrl}?${query.toString()}`, expiresAt };
    },

    async remove(key) {
      await cloudinary.post('destroy', {
        public_id: key,
        type: 'authenticated',
        invalidate: 'true',
        timestamp: unixSeconds(Date.now()),
      });
    },

    async removeAllOf(userId) {
      while (await cloudinary.deleteByPrefix(receiptPrefix(userId)));
    },
  };
}
