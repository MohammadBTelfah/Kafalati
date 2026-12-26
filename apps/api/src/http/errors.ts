import mongoose from 'mongoose';

export class AppError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
    readonly details: unknown = null,
  ) {
    super(message);
    this.name = 'AppError';
  }
}

export const unauthorized = (code: string, message: string) => new AppError(401, code, message);
export const conflict = (code: string, message: string) => new AppError(409, code, message);

const DUPLICATE_KEY = 11000;
export const isDuplicateKey = (error: unknown) =>
  error instanceof mongoose.mongo.MongoServerError && error.code === DUPLICATE_KEY;
