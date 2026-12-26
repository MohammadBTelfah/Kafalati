import { MongoMemoryReplSet } from 'mongodb-memory-server';

declare global {
  var mongoReplSet: MongoMemoryReplSet | undefined;
}

export default async function globalSetup(): Promise<void> {
  // A replica set, like production, so transactions behave the same in tests.
  globalThis.mongoReplSet = await MongoMemoryReplSet.create({ replSet: { count: 1 } });
  process.env.TEST_MONGODB_URI = globalThis.mongoReplSet.getUri();
}
