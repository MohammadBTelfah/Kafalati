import { z } from 'zod';
import { CATEGORIES } from '../products/products.schema.js';

const foundSchema = (value: z.ZodType) =>
  z
    .object({ value, confidence: z.number().min(0).max(1) })
    .nullable()
    .meta({ description: 'Null when it was not found' });

export const signedUploadSchema = z
  .object({
    imageKey: z.string().meta({
      description: 'Send this to scan the receipt, or save it in a product with a sync operation',
    }),
    url: z.url(),
    fields: z.record(z.string(), z.string()).meta({
      description: 'Send these as form fields, followed by the image as the field "file"',
    }),
    expiresAt: z.iso.datetime(),
  })
  .meta({ id: 'SignedUpload' });

export const signedLinkSchema = z
  .object({ url: z.url(), expiresAt: z.iso.datetime() })
  .meta({ id: 'SignedLink' });

export const imageKeySchema = z.string().regex(/^receipts\/[0-9a-f-]{36}\/[0-9a-f-]{36}$/);

export const receiptBodySchema = z
  .strictObject({ imageKey: imageKeySchema })
  .meta({ id: 'ReceiptRequest' });

export const scanResultSchema = z
  .object({
    sample: z.boolean().meta({ description: 'True when the server has no OCR and made this up' }),
    fields: z.object({
      name: foundSchema(z.string()),
      category: foundSchema(z.enum(CATEGORIES)),
      store: foundSchema(z.string()),
      price: foundSchema(z.int()).meta({
        description: 'Minor units of the currency, or of JOD when the currency is null',
      }),
      currency: foundSchema(z.string()),
      purchaseDate: foundSchema(z.iso.date()),
      warrantyMonths: foundSchema(z.int()),
      serialNumber: foundSchema(z.string()),
    }),
  })
  .meta({ id: 'ScanResult' });
