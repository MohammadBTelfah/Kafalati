import { Schema, model } from 'mongoose';

/** One small profile photo per user. Apart from the user, so reading a user stays light. */
const photoSchema = new Schema(
  {
    // The user's id.
    _id: { type: String, required: true },
    data: { type: Buffer, required: true },
  },
  { versionKey: false },
);

export const PhotoModel = model('Photo', photoSchema);
