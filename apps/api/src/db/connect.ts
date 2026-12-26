import mongoose from 'mongoose';
import { SessionModel } from '../modules/auth/session.model.js';
import { ProductModel } from '../modules/products/product.model.js';
import { PhotoModel } from '../modules/users/photo.model.js';
import { UserModel } from '../modules/users/user.model.js';

export async function connectDatabase(uri: string): Promise<void> {
  // A mistyped filter key must fail instead of silently matching other users' documents.
  mongoose.set('strictQuery', 'throw');
  await mongoose.connect(uri, { serverSelectionTimeoutMS: 10_000 });
  // Indexes, above all the unique email one, have to exist before the first request.
  await Promise.all([
    UserModel.init(),
    SessionModel.init(),
    ProductModel.init(),
    PhotoModel.init(),
  ]);
}

export async function disconnectDatabase(): Promise<void> {
  await mongoose.disconnect();
}
