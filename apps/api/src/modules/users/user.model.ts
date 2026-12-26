import { randomUUID } from 'node:crypto';
import { Schema, model, type InferSchemaType } from 'mongoose';

const userSchema = new Schema(
  {
    _id: { type: String, default: () => randomUUID() },
    email: { type: String, required: true, unique: true },
    fullName: { type: String, required: true },
    // Not verified and not unique: a wrong number must never block its real owner.
    phone: { type: String, required: true },
    photoVersion: { type: String, default: null },
    passwordHash: { type: String, required: true, select: false },
    // Last sync number given to this user's products.
    syncSeq: { type: Number, required: true, default: 0 },
  },
  { timestamps: true, versionKey: false },
);

export type UserRecord = InferSchemaType<typeof userSchema> & { _id: string };
export const UserModel = model('User', userSchema);
