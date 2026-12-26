import mongoose, { type ClientSession, type QueryFilter } from 'mongoose';
import { z } from 'zod';
import { AppError, conflict, isDuplicateKey, unauthorized } from '../../http/errors.js';
import { UserModel } from '../users/user.model.js';
import { addDays, addMonths, todayUtc } from './calendar-date.js';
import { ProductModel, type ProductRecord } from './product.model.js';
import type {
  CreateProduct,
  ListProducts,
  ProductDto,
  ProductPage,
  UpdateProduct,
} from './products.schema.js';

const SOON_DAYS = 30;
const cursorSchema = z.tuple([z.iso.date(), z.uuid()]);

const notFound = () => new AppError(404, 'NOT_FOUND', 'Product not found');
const owned = (userId: string, id: string) => ({ _id: id, userId, deletedAt: null });

export function toProductDto(product: ProductRecord): ProductDto {
  return {
    id: product._id,
    name: product.name,
    category: product.category,
    store: product.store ?? null,
    price: product.price ?? null,
    currency: product.currency,
    purchaseDate: product.purchaseDate,
    warrantyMonths: product.warrantyMonths,
    warrantyEndDate: product.warrantyEndDate,
    serialNumber: product.serialNumber ?? null,
    notes: product.notes ?? null,
    receiptImageKey: product.receiptImageKey ?? null,
    version: product.version,
    createdAt: product.createdAt.toISOString(),
    updatedAt: product.updatedAt.toISOString(),
  };
}

/**
 * Takes the user's next sync number. Every write does this first, inside its transaction, so
 * writes by one user run one after another and numbers become visible in increasing order.
 */
export async function nextSyncSeq(userId: string, session: ClientSession): Promise<number> {
  const user = await UserModel.findByIdAndUpdate(
    userId,
    { $inc: { syncSeq: 1 } },
    { returnDocument: 'after', session },
  ).lean();
  if (!user) throw unauthorized('UNAUTHENTICATED', 'Sign in to continue');
  return user.syncSeq;
}

export async function createProduct(userId: string, input: CreateProduct): Promise<ProductDto> {
  const { id, ...fields } = input;
  try {
    return await mongoose.connection.transaction(async (session) => {
      const syncSeq = await nextSyncSeq(userId, session);
      const product = new ProductModel({
        ...fields,
        _id: id,
        userId,
        warrantyEndDate: addMonths(fields.purchaseDate, fields.warrantyMonths),
        version: 1,
        syncSeq,
      });
      await product.save({ session });
      return toProductDto(product);
    });
  } catch (error) {
    if (isDuplicateKey(error)) throw conflict('PRODUCT_EXISTS', 'This product ID is already used');
    throw error;
  }
}

export async function getProduct(userId: string, id: string): Promise<ProductDto> {
  const product = await ProductModel.findOne(owned(userId, id)).lean();
  if (!product) throw notFound();
  return toProductDto(product);
}

export function updateProduct(
  userId: string,
  id: string,
  changes: UpdateProduct,
): Promise<ProductDto> {
  return mongoose.connection.transaction(async (session) => {
    const syncSeq = await nextSyncSeq(userId, session);
    const product = await ProductModel.findOne(owned(userId, id)).session(session);
    if (!product) throw notFound();
    product.set(changes);
    product.set({
      warrantyEndDate: addMonths(product.purchaseDate, product.warrantyMonths),
      version: product.version + 1,
      syncSeq,
    });
    await product.save({ session });
    return toProductDto(product);
  });
}

/** Keeps the record with `deletedAt`, so other devices learn about the deletion when they sync. */
export async function deleteProduct(userId: string, id: string): Promise<void> {
  await mongoose.connection.transaction(async (session) => {
    const syncSeq = await nextSyncSeq(userId, session);
    const result = await ProductModel.updateOne(
      owned(userId, id),
      { $set: { deletedAt: new Date(), syncSeq }, $inc: { version: 1 } },
      { session },
    );
    if (result.matchedCount === 0) throw notFound();
  });
}

function statusFilter(status: ListProducts['status'], today: string) {
  const lastSoonDay = addDays(today, SOON_DAYS);
  switch (status) {
    case 'expired':
      return { $lt: today };
    case 'soon':
      return { $gte: today, $lte: lastSoonDay };
    case 'valid':
      return { $gt: lastSoonDay };
    case undefined:
      return null;
  }
}

const encodeCursor = (last: ProductRecord) =>
  Buffer.from(JSON.stringify([last.warrantyEndDate, last._id])).toString('base64url');

function decodeCursor(cursor: string): [endDate: string, id: string] {
  try {
    return cursorSchema.parse(JSON.parse(Buffer.from(cursor, 'base64url').toString()));
  } catch {
    throw new AppError(400, 'INVALID_CURSOR', 'The cursor is not valid');
  }
}

/** Sorted by nearest warranty end. The ID breaks ties, so pages never skip or repeat a product. */
export async function listProducts(userId: string, query: ListProducts): Promise<ProductPage> {
  const conditions: QueryFilter<ProductRecord>[] = [{ userId, deletedAt: null }];

  const warrantyEndDate = statusFilter(query.status, query.today ?? todayUtc());
  if (warrantyEndDate) conditions.push({ warrantyEndDate });

  if (query.search) {
    const contains = { $regex: RegExp.escape(query.search), $options: 'i' };
    conditions.push({
      $or: [{ name: contains }, { store: contains }, { serialNumber: contains }],
    });
  }
  if (query.cursor) {
    const [endDate, id] = decodeCursor(query.cursor);
    conditions.push({
      $or: [{ warrantyEndDate: { $gt: endDate } }, { warrantyEndDate: endDate, _id: { $gt: id } }],
    });
  }

  const found = await ProductModel.find({ $and: conditions })
    .sort({ warrantyEndDate: 1, _id: 1 })
    .limit(query.limit + 1)
    .lean();
  const page = found.slice(0, query.limit);
  const last = page.at(-1);
  return {
    items: page.map(toProductDto),
    nextCursor: last && found.length > query.limit ? encodeCursor(last) : null,
  };
}
