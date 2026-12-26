import { createApp, receiptsFrom } from './app.js';
import { loadConfig } from './config/env.js';
import { connectDatabase, disconnectDatabase } from './db/connect.js';
import { createLogger } from './http/logger.js';
import { startImageCleanup } from './modules/receipts/receipt-cleanup.js';

const config = loadConfig(process.env);
const logger = createLogger(config.LOG_LEVEL);
const receipts = receiptsFrom(config);

await connectDatabase(config.MONGODB_URI);
const server = createApp(config, logger, receipts).listen(config.PORT, (error) => {
  if (error) throw error;
  logger.info({ port: config.PORT }, 'API listening');
});
const stopCleanup = receipts.storage && startImageCleanup(receipts.storage, logger);

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.once(signal, () => {
    logger.info({ signal }, 'Shutting down');
    stopCleanup?.();
    server.close(() => {
      void disconnectDatabase().finally(() => process.exit(0));
    });
  });
}
