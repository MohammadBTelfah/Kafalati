import type { RequestHandler } from 'express';
import { AppError } from '../../http/errors.js';
import { authOf } from '../auth/require-auth.js';
import type { ReceiptStorage } from '../receipts/receipt-storage.js';
import { updateMeBodySchema } from './users.schema.js';
import {
  deleteAccount,
  deletePhoto,
  getPhoto,
  getUser,
  savePhoto,
  updateUser,
} from './users.service.js';

export const getMe: RequestHandler = async (_req, res) => {
  res.json(await getUser(authOf(res).userId));
};

export const patchMe: RequestHandler = async (req, res) => {
  res.json(await updateUser(authOf(res).userId, updateMeBodySchema.parse(req.body)));
};

export const deleteMe =
  (receipts: ReceiptStorage | null): RequestHandler =>
  async (_req, res) => {
    const { userId } = authOf(res);
    // Images go first: if this fails, the account is still there and the user can try again.
    await receipts?.removeAllOf(userId);
    await deleteAccount(userId);
    res.status(204).end();
  };

export const getMyPhoto: RequestHandler = async (_req, res) => {
  const photo = await getPhoto(authOf(res).userId);
  res.set('Cache-Control', 'private, no-cache').type('jpeg').send(photo);
};

export const putMyPhoto: RequestHandler = async (req, res) => {
  const file: unknown = req.body;
  // The body parser leaves other content types unread.
  if (!Buffer.isBuffer(file)) {
    throw new AppError(415, 'UNSUPPORTED_MEDIA_TYPE', 'Send a JPEG, PNG or WebP image');
  }
  res.json(await savePhoto(authOf(res).userId, file));
};

export const deleteMyPhoto: RequestHandler = async (_req, res) => {
  await deletePhoto(authOf(res).userId);
  res.status(204).end();
};
