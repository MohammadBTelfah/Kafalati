import { randomUUID } from 'node:crypto';
import mongoose from 'mongoose';
import { AppError, unauthorized } from '../../http/errors.js';
import { SessionModel } from '../auth/session.model.js';
import { ProductModel } from '../products/product.model.js';
import { SyncOperationModel } from '../sync/sync-operation.model.js';
import { PhotoModel } from './photo.model.js';
import { normalizePhoto } from './photo.js';
import { UserModel, type UserRecord } from './user.model.js';
import type { ProfileChanges, UserDto } from './users.schema.js';

const signInAgain = () => unauthorized('UNAUTHENTICATED', 'Sign in to continue');

export function toUserDto(user: Omit<UserRecord, 'passwordHash' | 'syncSeq'>): UserDto {
  return {
    id: user._id,
    email: user.email,
    fullName: user.fullName,
    phone: user.phone,
    photoVersion: user.photoVersion ?? null,
    createdAt: user.createdAt.toISOString(),
  };
}

export async function getUser(userId: string): Promise<UserDto> {
  const user = await UserModel.findById(userId).lean();
  if (!user) throw signInAgain();
  return toUserDto(user);
}

export async function updateUser(userId: string, changes: ProfileChanges): Promise<UserDto> {
  const user = await UserModel.findByIdAndUpdate(userId, changes, {
    returnDocument: 'after',
  }).lean();
  if (!user) throw signInAgain();
  return toUserDto(user);
}

export async function getPhoto(userId: string): Promise<Buffer> {
  const photo = await PhotoModel.findById(userId);
  if (!photo) throw new AppError(404, 'NOT_FOUND', 'Resource not found');
  return photo.data;
}

export async function savePhoto(userId: string, file: Buffer): Promise<UserDto> {
  const data = await normalizePhoto(file);
  return mongoose.connection.transaction(async (session) => {
    // The user goes first, so a photo is never left behind by an account being deleted.
    const user = await UserModel.findByIdAndUpdate(
      userId,
      { photoVersion: randomUUID() },
      { session, returnDocument: 'after' },
    ).lean();
    if (!user) throw signInAgain();
    await PhotoModel.updateOne({ _id: userId }, { data }, { session, upsert: true });
    return toUserDto(user);
  });
}

export async function deletePhoto(userId: string): Promise<void> {
  await mongoose.connection.transaction(async (session) => {
    await UserModel.updateOne({ _id: userId }, { photoVersion: null }, { session });
    await PhotoModel.deleteOne({ _id: userId }, { session });
  });
}

/**
 * Removes the records completely. Unlike a deleted product, nothing is left to sync.
 * Only the keys of its images stay for a week: a phone may still be uploading one of them, and
 * the cleanup then finds and deletes it.
 */
export async function deleteAccount(userId: string): Promise<void> {
  await mongoose.connection.transaction(async (session) => {
    // The user goes first: a product being saved at the same time then conflicts and fails.
    await UserModel.deleteOne({ _id: userId }, { session });
    await PhotoModel.deleteOne({ _id: userId }, { session });
    await ProductModel.deleteMany({ userId }, { session });
    await SyncOperationModel.deleteMany({ userId }, { session });
    await SessionModel.deleteMany({ userId }, { session });
  });
}
