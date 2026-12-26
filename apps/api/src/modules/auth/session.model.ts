import { randomUUID } from 'node:crypto';
import { Schema, model } from 'mongoose';

/**
 * One document per signed-in device: this is the refresh token "family".
 * Only the hash of the current token is kept, so a correctly signed token
 * with any other hash must be an old one that was already used.
 */
const sessionSchema = new Schema(
  {
    _id: { type: String, default: () => randomUUID() },
    userId: { type: String, required: true, index: true },
    refreshTokenHash: { type: String, required: true },
    expiresAt: { type: Date, required: true, expires: 0 },
  },
  { timestamps: true, versionKey: false },
);

export const SessionModel = model('Session', sessionSchema);
