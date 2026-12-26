import { z } from 'zod';

export const CATEGORIES = [
  'phones',
  'computers',
  'tv_audio',
  'home_appliances',
  'kitchen',
  'tools',
  'other',
] as const;
export const STATUSES = ['valid', 'soon', 'expired'] as const;

const nullableText = (max: number) => z.string().trim().min(1).max(max).nullable();
const calendarDate = z.iso.date().meta({ example: '2026-01-31' });

const fields = {
  name: z.string().trim().min(1).max(120),
  category: z.enum(CATEGORIES),
  store: nullableText(120),
  price: z.int().min(0).max(1_000_000_000_000).nullable().meta({
    description: 'Integer in minor units of the currency. JOD has 3 decimals: 12.500 JOD is 12500',
    example: 12500,
  }),
  currency: z
    .string()
    .regex(/^[A-Z]{3}$/)
    .meta({ description: 'ISO 4217 code', example: 'JOD' }),
  purchaseDate: calendarDate.refine((d) => d >= '1970-01-01' && d <= '2100-12-31', {
    message: 'must be between 1970 and 2100',
  }),
  warrantyMonths: z.int().min(1).max(600),
  serialNumber: nullableText(120),
  notes: nullableText(2000),
};

export const createProductBodySchema = z
  .strictObject({
    id: z.uuid().meta({ description: 'Created on the device' }),
    ...fields,
    category: fields.category.default('other'),
    store: fields.store.default(null),
    price: fields.price.default(null),
    currency: fields.currency.default('JOD'),
    serialNumber: fields.serialNumber.default(null),
    notes: fields.notes.default(null),
  })
  .meta({ id: 'CreateProductRequest' });

// Built from the fields without defaults, so a missing field is never reset.
export const updateProductBodySchema = z
  .strictObject(fields)
  .partial()
  .refine((body) => Object.keys(body).length > 0, { message: 'must change at least one field' })
  .meta({ id: 'UpdateProductRequest' });

export const productParamsSchema = z.object({ id: z.uuid() });

export const listProductsQuerySchema = z.object({
  cursor: z.string().max(500).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  search: z.string().trim().max(100).optional(),
  status: z.enum(STATUSES).optional(),
  today: calendarDate.optional().meta({
    description: "The user's local date, used by the status filter. Defaults to today in UTC",
  }),
});

export const productSchema = z
  .object({
    id: z.uuid(),
    ...fields,
    warrantyEndDate: calendarDate,
    receiptImageKey: z.string().nullable(),
    version: z.int(),
    createdAt: z.iso.datetime(),
    updatedAt: z.iso.datetime(),
  })
  .meta({ id: 'Product' });

export const productPageSchema = z
  .object({
    items: z.array(productSchema),
    nextCursor: z.string().nullable().meta({ description: 'Null on the last page' }),
  })
  .meta({ id: 'ProductPage' });

export type CreateProduct = z.infer<typeof createProductBodySchema>;
export type UpdateProduct = z.infer<typeof updateProductBodySchema>;
export type ListProducts = z.infer<typeof listProductsQuerySchema>;
export type ProductDto = z.infer<typeof productSchema>;
export type ProductPage = z.infer<typeof productPageSchema>;
