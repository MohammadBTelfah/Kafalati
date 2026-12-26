import { z } from 'zod';
import { AppError } from '../../http/errors.js';
import type { Cloudinary } from './cloudinary.js';
import { unixSeconds } from './receipt-storage.js';
import { toLines, type Word } from './text-lines.js';

/** Reads the text of a stored image, line by line from the top. */
export interface OcrProvider {
  /** True when the text is made up, so the app can say so. */
  readonly sample: boolean;
  read(key: string): Promise<string[]>;
}

/** For development without an OCR account. The text is always the same. */
export const mockOcr: OcrProvider = {
  sample: true,
  read: () =>
    Promise.resolve([
      'معرض النور للأجهزة',
      'التاريخ: 14/11/2026',
      'ثلاجة سامسونج 450 لتر 485.500',
      'S/N: RS68A8820S9',
      'المجموع: 485.500 د.أ',
      'كفالة سنتان',
    ]),
};

const vertex = z.object({ x: z.number().default(0), y: z.number().default(0) });
const annotation = z.object({
  description: z.string(),
  boundingPoly: z.object({ vertices: z.array(vertex) }).optional(),
});
const responseSchema = z.object({
  info: z.object({
    ocr: z.object({
      adv_ocr: z.object({
        status: z.literal('complete'),
        data: z.array(z.object({ textAnnotations: z.array(annotation).default([]) })),
      }),
    }),
  }),
});

const toWord = ({ description, boundingPoly }: z.infer<typeof annotation>): Word[] => {
  const corners = boundingPoly?.vertices ?? [];
  if (corners.length === 0) return [];
  const xs = corners.map((c) => c.x);
  const ys = corners.map((c) => c.y);
  return [
    {
      text: description,
      left: Math.min(...xs),
      right: Math.max(...xs),
      top: Math.min(...ys),
      bottom: Math.max(...ys),
    },
  ];
};

/** Cloudinary's OCR add-on, which uses Google Vision. It must be turned on in the account. */
export function cloudinaryOcr(cloudinary: Cloudinary): OcrProvider {
  return {
    sample: false,
    async read(key) {
      const body = await cloudinary.post('explicit', {
        public_id: key,
        type: 'authenticated',
        ocr: 'adv_ocr:ar',
        timestamp: unixSeconds(Date.now()),
      });
      if (body === null) throw new AppError(404, 'NOT_FOUND', 'Image not found');
      // Without the add-on, Cloudinary answers normally and only leaves this part out.
      const parsed = responseSchema.safeParse(body);
      if (!parsed.success) {
        throw new AppError(503, 'OCR_UNAVAILABLE', 'Reading receipts is not available right now');
      }
      return parsed.data.info.ocr.adv_ocr.data.flatMap(({ textAnnotations }) => {
        // The first entry is the whole text, the others are its words.
        const [whole, ...rest] = textAnnotations;
        const words = rest.flatMap(toWord);
        return words.length > 0 ? toLines(words) : (whole?.description.split('\n') ?? []);
      });
    },
  };
}
