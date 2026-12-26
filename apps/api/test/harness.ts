import { randomBytes, randomUUID } from 'node:crypto';
import mongoose from 'mongoose';
import type { DestinationStream } from 'pino';
import request from 'supertest';
import { createApp } from '../src/app.js';
import { loadConfig } from '../src/config/env.js';
import { connectDatabase, disconnectDatabase } from '../src/db/connect.js';
import { createLogger } from '../src/http/logger.js';
import type { Receipts } from '../src/modules/receipts/receipts.routes.js';

export const accessSecret = randomBytes(32).toString('hex');
export const refreshSecret = randomBytes(32).toString('hex');
export const credentials = { email: 'sara@example.com', password: 'correct horse battery' };
export const registration = { ...credentials, fullName: 'سارة أحمد', phone: '+962790000000' };

function databaseUri(): string {
  const uri = new URL(process.env.TEST_MONGODB_URI ?? '');
  uri.pathname = `/test-${randomUUID()}`;
  return uri.toString();
}

/** Gives each test file its own database, emptied before every test. */
export function useDatabase(): void {
  beforeAll(() => connectDatabase(databaseUri()));
  beforeEach(async () => {
    await Promise.all(Object.values(mongoose.models).map((model) => model.deleteMany({})));
  });
  afterAll(async () => {
    await mongoose.connection.dropDatabase();
    await disconnectDatabase();
  });
}

/** A new app has new rate-limit counters, so tests do not affect each other. */
export function api(
  options: { env?: NodeJS.ProcessEnv; logs?: DestinationStream; receipts?: Receipts } = {},
) {
  const config = loadConfig({
    NODE_ENV: 'test',
    MONGODB_URI: 'mongodb://unused',
    JWT_ACCESS_SECRET: accessSecret,
    JWT_REFRESH_SECRET: refreshSecret,
    ...options.env,
  });
  const logger = createLogger(options.logs ? 'trace' : 'silent', options.logs);
  return request(createApp(config, logger, options.receipts));
}

export async function signUp(client: ReturnType<typeof api>, email = credentials.email) {
  const res = await client.post('/v1/auth/register').send({ ...registration, email });
  expect(res.status).toBe(201);
  return res.body as {
    user: { id: string };
    tokens: { accessToken: string; refreshToken: string };
  };
}
