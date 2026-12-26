import { Schema, model, type InferSchemaType } from 'mongoose';
import { CATEGORIES } from './products.schema.js';

const productSchema = new Schema(
  {
    _id: { type: String, required: true },
    userId: { type: String, required: true },
    name: { type: String, required: true },
    category: { type: String, enum: CATEGORIES, required: true },
    store: { type: String, default: null },
    price: { type: Number, default: null },
    currency: { type: String, required: true },
    purchaseDate: { type: String, required: true },
    warrantyMonths: { type: Number, required: true },
    warrantyEndDate: { type: String, required: true },
    serialNumber: { type: String, default: null },
    notes: { type: String, default: null },
    receiptImageKey: { type: String, default: null },
    version: { type: Number, required: true },
    syncSeq: { type: Number, required: true },
    deletedAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);
productSchema.index({ userId: 1, deletedAt: 1, warrantyEndDate: 1, _id: 1 });
productSchema.index({ userId: 1, syncSeq: 1 });

export type ProductRecord = InferSchemaType<typeof productSchema> & { _id: string };
export const ProductModel = model('Product', productSchema);
