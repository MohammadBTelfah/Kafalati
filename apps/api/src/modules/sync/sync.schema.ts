import { z } from 'zod';
import { createProductBodySchema, productSchema } from '../products/products.schema.js';
import { imageKeySchema } from '../receipts/receipts.schema.js';

export const MAX_OPERATIONS = 20;

const fields = {
  ...createProductBodySchema.omit({ id: true }).shape,
  receiptImageKey: imageKeySchema.nullable(),
};

/** `base` is the value the user saw before the change. It shows whether another device was faster. */
const change = <T extends z.ZodType>(value: T) =>
  z.strictObject({ base: z.union([z.string().max(2000), z.number()]).nullable(), value });

const changesSchema = z
  .strictObject({
    name: change(fields.name),
    category: change(fields.category.unwrap()),
    store: change(fields.store.unwrap()),
    price: change(fields.price.unwrap()),
    currency: change(fields.currency.unwrap()),
    purchaseDate: change(fields.purchaseDate),
    warrantyMonths: change(fields.warrantyMonths),
    serialNumber: change(fields.serialNumber.unwrap()),
    notes: change(fields.notes.unwrap()),
    receiptImageKey: change(fields.receiptImageKey),
  })
  .partial()
  .refine((changes) => Object.keys(changes).length > 0, { message: 'must change a field' })
  .refine((changes) => !changes.price === !changes.currency, {
    message: 'price and currency must be sent together, because the price depends on the currency',
  });

const target = { opId: z.uuid(), productId: z.uuid() };

export const targetSchema = z.object({ productId: z.uuid() });

export const operationSchema = z
  .discriminatedUnion('type', [
    z.strictObject({ ...target, type: z.literal('create'), fields: z.strictObject(fields) }),
    z.strictObject({ ...target, type: z.literal('update'), changes: changesSchema }),
    z.strictObject({ ...target, type: z.literal('delete') }),
    z.strictObject({ ...target, type: z.literal('restore') }),
  ])
  .meta({ id: 'SyncOperation' });

/**
 * Only the envelope. Each operation is checked on its own, so a bad one is rejected without
 * holding back the others.
 */
export const pushEnvelopeSchema = z.strictObject({
  operations: z
    .array(z.looseObject({ opId: z.uuid() }))
    .min(1)
    .max(MAX_OPERATIONS),
});

export const pushBodySchema = z
  .strictObject({ operations: z.array(operationSchema).min(1).max(MAX_OPERATIONS) })
  .meta({ id: 'SyncPushRequest' });

export const pullQuerySchema = z.object({
  cursor: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(200).default(100),
});

export const syncProductSchema = productSchema
  .extend({ deletedAt: z.iso.datetime().nullable() })
  .meta({ id: 'SyncProduct' });

const fieldValue = z.union([z.string(), z.number()]).nullable();

export const conflictSchema = z
  .object({ field: z.string(), yours: fieldValue, saved: fieldValue })
  .meta({ id: 'SyncConflict' });

export const resultSchema = z
  .object({
    opId: z.uuid(),
    status: z.enum(['applied', 'conflict', 'rejected']),
    code: z.string().nullable().meta({ description: 'Why the operation was rejected' }),
    conflicts: z
      .array(conflictSchema)
      .meta({ description: 'Fields that kept the saved value. The other fields were merged.' }),
    product: syncProductSchema.nullable().meta({ description: 'The product as it is now' }),
  })
  .meta({ id: 'SyncResult' });

export const pushResponseSchema = z
  .object({ results: z.array(resultSchema) })
  .meta({ id: 'SyncPushResponse' });

export const pullResponseSchema = z
  .object({
    changes: z.array(syncProductSchema),
    cursor: z.int().meta({ description: 'Send this with the next request' }),
    hasMore: z.boolean(),
  })
  .meta({ id: 'SyncPullResponse' });

export type Operation = z.infer<typeof operationSchema>;
export type Changes = z.infer<typeof changesSchema>;
export type Conflict = z.infer<typeof conflictSchema>;
export type SyncResult = z.infer<typeof resultSchema>;
export type SyncProduct = z.infer<typeof syncProductSchema>;
export type PullQuery = z.infer<typeof pullQuerySchema>;
export type PullResponse = z.infer<typeof pullResponseSchema>;
