import cors from 'cors';
import express, { type Express } from 'express';
import helmet from 'helmet';
import type { Logger } from 'pino';
import type { Config } from './config/env.js';
import { errorHandler, notFoundHandler } from './http/error-handler.js';
import { requestLogger } from './http/logger.js';
import { createRateLimiters } from './http/rate-limit.js';
import { authRouter } from './modules/auth/auth.routes.js';
import { createAuthService } from './modules/auth/auth.service.js';
import { createRequireAuth } from './modules/auth/require-auth.js';
import { createTokenService } from './modules/auth/tokens.js';
import { healthRouter } from './modules/health/health.routes.js';
import { productsRouter } from './modules/products/products.routes.js';
import { createCloudinary } from './modules/receipts/cloudinary.js';
import { cloudinaryOcr, mockOcr } from './modules/receipts/ocr.js';
import { cloudinaryStorage } from './modules/receipts/receipt-storage.js';
import { receiptsRouter, type Receipts } from './modules/receipts/receipts.routes.js';
import { syncRouter } from './modules/sync/sync.routes.js';
import { usersRouter } from './modules/users/users.routes.js';

export function receiptsFrom(config: Config): Receipts {
  if (!config.cloudinary) return { storage: null, ocr: mockOcr };
  const cloudinary = createCloudinary(config.cloudinary);
  return {
    storage: cloudinaryStorage(cloudinary),
    ocr: config.OCR_PROVIDER === 'cloudinary' ? cloudinaryOcr(cloudinary) : mockOcr,
  };
}

export function createApp(
  config: Config,
  logger: Logger,
  receipts: Receipts = receiptsFrom(config),
): Express {
  const app = express();
  const limits = createRateLimiters();
  const tokenService = createTokenService({
    access: config.JWT_ACCESS_SECRET,
    refresh: config.JWT_REFRESH_SECRET,
  });
  const authService = createAuthService(tokenService, logger);
  const requireAuth = createRequireAuth(authService);

  app.set('trust proxy', config.TRUST_PROXY_HOPS);
  app.use(requestLogger(logger));
  app.use(
    helmet({
      contentSecurityPolicy: {
        useDefaults: false,
        directives: { defaultSrc: ["'none'"], frameAncestors: ["'none'"] },
      },
      frameguard: { action: 'deny' },
    }),
  );
  app.use(
    cors({ origin: config.CORS_ORIGINS, methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'] }),
  );

  // Before the rate limiter, so platform health checks never use up the limit.
  app.use(healthRouter());
  app.use(limits.global);
  // Twenty operations with long notes, before and after the change.
  app.use('/v1/sync', express.json({ limit: '1mb' }));
  app.use(express.json({ limit: '100kb' }));

  app.use('/v1/auth', authRouter(authService, requireAuth, limits));
  app.use('/v1/products', productsRouter(requireAuth));
  app.use('/v1/sync', syncRouter(requireAuth));
  app.use('/v1', usersRouter(requireAuth, limits, receipts.storage));
  app.use('/v1', receiptsRouter(requireAuth, limits, receipts));

  app.use(notFoundHandler);
  app.use(errorHandler);
  return app;
}
