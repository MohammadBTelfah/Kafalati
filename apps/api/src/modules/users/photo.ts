import sharp from 'sharp';
import { AppError } from '../../http/errors.js';

export const PHOTO_TYPES = ['image/jpeg', 'image/png', 'image/webp'];
export const PHOTO_MAX_BYTES = 2 * 1024 * 1024;
const PHOTO_SIDE = 512;
const MAX_PIXELS = 25_000_000;

const invalidPhoto = () =>
  new AppError(400, 'INVALID_PHOTO', 'The file is not a readable JPEG, PNG or WebP image');

/** The first bytes decide, never the declared type: sharp would also open SVG and others. */
function isAllowedFormat(file: Buffer): boolean {
  const ascii = (start: number, end: number) => file.toString('latin1', start, end);
  return (
    file.subarray(0, 3).equals(Buffer.from([0xff, 0xd8, 0xff])) ||
    file.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) ||
    (ascii(0, 4) === 'RIFF' && ascii(8, 12) === 'WEBP')
  );
}

/**
 * Draws the image again as a small square JPEG. Only pixels survive, so the place where the
 * photo was taken and anything hidden in the file are gone.
 */
export async function normalizePhoto(file: Buffer): Promise<Buffer> {
  if (!isAllowedFormat(file)) throw invalidPhoto();
  try {
    return await sharp(file, { limitInputPixels: MAX_PIXELS })
      .rotate()
      .resize(PHOTO_SIDE, PHOTO_SIDE, { fit: 'cover' })
      .flatten({ background: '#ffffff' })
      .jpeg({ quality: 82 })
      .toBuffer();
  } catch {
    throw invalidPhoto();
  }
}
