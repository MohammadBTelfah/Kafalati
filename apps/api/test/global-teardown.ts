export default async function globalTeardown(): Promise<void> {
  await globalThis.mongoReplSet?.stop();
}
