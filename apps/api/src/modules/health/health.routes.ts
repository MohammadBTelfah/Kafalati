import { Router } from 'express';
import mongoose from 'mongoose';
import { AppError } from '../../http/errors.js';

export function healthRouter(): Router {
  const router = Router();
  router.get('/health', async (_req, res) => {
    try {
      if (mongoose.connection.readyState !== mongoose.ConnectionStates.connected) throw new Error();
      await mongoose.connection.db?.admin().ping({ timeoutMS: 2000 });
    } catch {
      throw new AppError(503, 'DATABASE_UNAVAILABLE', 'Database is not reachable');
    }
    res.json({ status: 'ok' });
  });
  return router;
}
