import { Schema, model, type InferSchemaType } from 'mongoose';

const imageSchema = new Schema(
  {
    /** The key in the image storage. */
    _id: { type: String, required: true },
    userId: { type: String, required: true },
    /** When to look whether a product still uses the image. */
    checkAt: { type: Date, required: true, index: true },
  },
  { versionKey: false },
);

export type ReceiptImageRecord = InferSchemaType<typeof imageSchema> & { _id: string };

/** Every key that was handed out, so an image that no product uses can be found and deleted. */
export const ReceiptImageModel = model('ReceiptImage', imageSchema);
