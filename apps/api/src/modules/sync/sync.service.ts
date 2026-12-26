import mongoose, { type ClientSession } from 'mongoose';
import { isDuplicateKey } from '../../http/errors.js';
import { addMonths } from '../products/calendar-date.js';
import { ProductModel, type ProductRecord } from '../products/product.model.js';
import { nextSyncSeq, toProductDto } from '../products/products.service.js';
import { ReceiptImageModel } from '../receipts/receipt-image.model.js';
import { mergeChanges } from './merge.js';
import { SyncOperationModel } from './sync-operation.model.js';
import {
  operationSchema,
  targetSchema,
  type Conflict,
  type Operation,
  type PullQuery,
  type PullResponse,
  type SyncProduct,
  type SyncResult,
} from './sync.schema.js';

type Outcome = Pick<SyncResult, 'status' | 'code' | 'conflicts'>;

const applied: Outcome = { status: 'applied', code: null, conflicts: [] };
const rejected = (code: string): Outcome => ({ status: 'rejected', code, conflicts: [] });
const conflict = (conflicts: Conflict[]): Outcome => ({
  status: 'conflict',
  code: null,
  conflicts,
});

const toSyncProduct = (product: ProductRecord): SyncProduct => ({
  ...toProductDto(product),
  deletedAt: product.deletedAt?.toISOString() ?? null,
});

/** Changes made after `cursor`, oldest first. Deleted products are included as deleted. */
export async function pull(userId: string, { cursor, limit }: PullQuery): Promise<PullResponse> {
  const found = await ProductModel.find({ userId, syncSeq: { $gt: cursor } })
    .sort({ syncSeq: 1 })
    .limit(limit + 1)
    .lean();
  const page = found.slice(0, limit);
  return {
    changes: page.map(toSyncProduct),
    cursor: page.at(-1)?.syncSeq ?? cursor,
    hasMore: found.length > limit,
  };
}

/** One after another, because a later operation can depend on an earlier one. */
export async function push(userId: string, operations: { opId: string }[]): Promise<SyncResult[]> {
  const results: SyncResult[] = [];
  for (const operation of operations) results.push(await run(userId, operation));
  return results;
}

async function run(userId: string, input: { opId: string }): Promise<SyncResult> {
  const { opId } = input;
  const parsed = operationSchema.safeParse(input);
  if (!parsed.success) {
    // The device needs to know whether the product exists here.
    const { productId } = targetSchema.safeParse(input).data ?? {};
    return { opId, ...rejected('VALIDATION_ERROR'), product: await current(userId, productId) };
  }
  const operation = parsed.data;

  let outcome: Outcome;
  try {
    outcome = await mongoose.connection.transaction(async (session) => {
      // Also makes a copy of this operation that arrives at the same time wait or retry.
      const syncSeq = await nextSyncSeq(userId, session);
      const _id = `${userId}:${opId}`;
      const done = await SyncOperationModel.findById(_id).session(session).lean();
      if (done) return { status: done.status, code: done.code, conflicts: done.conflicts };

      const result = await apply(userId, operation, syncSeq, session);
      await SyncOperationModel.create([{ _id, userId, ...result }], { session });
      return result;
    });
  } catch (error) {
    if (!isDuplicateKey(error)) throw error;
    outcome = rejected('PRODUCT_EXISTS');
  }
  return { opId, ...outcome, product: await current(userId, operation.productId) };
}

async function current(userId: string, productId: string | undefined) {
  if (!productId) return null;
  const product = await ProductModel.findOne({ _id: productId, userId }).lean();
  return product && toSyncProduct(product);
}

async function apply(
  userId: string,
  operation: Operation,
  syncSeq: number,
  session: ClientSession,
): Promise<Outcome> {
  const { productId } = operation;
  const product = await ProductModel.findOne({ _id: productId, userId }).session(session);

  const imageKey =
    operation.type === 'create'
      ? operation.fields.receiptImageKey
      : operation.type === 'update'
        ? operation.changes.receiptImageKey?.value
        : null;
  if (imageKey) {
    const owned = await ReceiptImageModel.exists({ _id: imageKey, userId }).session(session);
    if (!owned) return rejected('IMAGE_NOT_FOUND');
  }

  if (operation.type === 'create') {
    // The first answer was lost and the record of it has expired.
    if (product) return applied;
    const { fields } = operation;
    const warrantyEndDate = addMonths(fields.purchaseDate, fields.warrantyMonths);
    await new ProductModel({
      ...fields,
      _id: productId,
      userId,
      warrantyEndDate,
      version: 1,
      syncSeq,
    }).save({ session });
    return applied;
  }
  if (!product) return rejected('NOT_FOUND');

  let conflicts: Conflict[] = [];
  if (operation.type === 'update') {
    if (product.deletedAt) {
      // The deletion stays, but the user learns about it and can bring the product back.
      return conflict(
        Object.entries(operation.changes).map(([field, { value }]) => ({
          field,
          yours: value,
          saved: product.get(field) as Conflict['saved'],
        })),
      );
    }
    const merged = mergeChanges(product, operation.changes);
    conflicts = merged.conflicts;
    product.set(merged.accepted);
    product.warrantyEndDate = addMonths(product.purchaseDate, product.warrantyMonths);
  } else if (operation.type === 'restore') {
    product.deletedAt = null;
  } else {
    product.deletedAt ??= new Date();
  }

  if (product.isModified()) {
    product.set({ version: product.version + 1, syncSeq });
    await product.save({ session });
  }
  return conflicts.length > 0 ? conflict(conflicts) : applied;
}
