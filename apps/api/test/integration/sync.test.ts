import { randomUUID } from 'node:crypto';
import { mockOcr } from '../../src/modules/receipts/ocr.js';
import { deleteUnusedImages, GRACE } from '../../src/modules/receipts/receipt-cleanup.js';
import { ReceiptImageModel } from '../../src/modules/receipts/receipt-image.model.js';
import { SyncOperationModel } from '../../src/modules/sync/sync-operation.model.js';
import type { SyncProduct, SyncResult } from '../../src/modules/sync/sync.schema.js';
import { FakeStorage } from '../fake-storage.js';
import { api, signUp, useDatabase } from '../harness.js';

useDatabase();

let client: ReturnType<typeof api>;
let storage: FakeStorage;
let sara: string;
let omar: string;
beforeEach(async () => {
  storage = new FakeStorage();
  client = api({ receipts: { storage, ocr: mockOcr } });
  sara = (await signUp(client)).tokens.accessToken;
  omar = (await signUp(client, 'omar@example.com')).tokens.accessToken;
});

const fields = {
  name: 'Fridge',
  category: 'kitchen',
  store: null,
  price: 12500,
  currency: 'JOD',
  purchaseDate: '2026-01-31',
  warrantyMonths: 1,
  serialNumber: null,
  notes: null,
  receiptImageKey: null,
};
const op = (type: string, productId: string, rest: object = {}) => ({
  opId: randomUUID(),
  type,
  productId,
  ...rest,
});
const send = (token: string, operations: object[]) =>
  client.post('/v1/sync').set('Authorization', `Bearer ${token}`).send({ operations });
async function push(token: string, ...operations: object[]) {
  const res = await send(token, operations);
  expect(res.status).toBe(200);
  return (res.body as { results: SyncResult[] }).results;
}
async function pull(token: string, query = '') {
  const res = await client.get(`/v1/sync${query}`).set('Authorization', `Bearer ${token}`);
  expect(res.status).toBe(200);
  return res.body as { changes: SyncProduct[]; cursor: number; hasMore: boolean };
}
async function add(token = sara, overrides: object = {}) {
  const id = randomUUID();
  const [result] = await push(token, op('create', id, { fields: { ...fields, ...overrides } }));
  expect(result?.status).toBe('applied');
  return id;
}
async function uploadKey(token = sara) {
  const res = await client.post('/v1/uploads/sign').set('Authorization', `Bearer ${token}`);
  return (res.body as { imageKey: string }).imageKey;
}

describe('push', () => {
  it('creates a product once, however often it is sent', async () => {
    const id = randomUUID();
    const create = op('create', id, { fields });
    const [first] = await push(sara, create);
    expect(first).toMatchObject({
      opId: create.opId,
      status: 'applied',
      product: { id, warrantyEndDate: '2026-02-28', version: 1, deletedAt: null },
    });
    expect(await push(sara, create)).toEqual([first]);
    expect((await pull(sara)).changes).toHaveLength(1);
  });

  it('does not run an old operation again after a newer change', async () => {
    const id = await add();
    const rename = op('update', id, { changes: { name: { base: 'Fridge', value: 'One' } } });
    await push(sara, rename);
    await push(sara, op('update', id, { changes: { name: { base: 'One', value: 'Fridge' } } }));
    const [again] = await push(sara, rename);
    expect(again).toMatchObject({ status: 'applied', product: { name: 'Fridge' } });
  });

  it('runs a copy that arrives at the same time only once', async () => {
    const id = await add();
    const rename = op('update', id, { changes: { name: { base: 'Fridge', value: 'One' } } });
    const results = await Promise.all([push(sara, rename), push(sara, rename)]);
    expect(results.flat().map((r) => r.status)).toEqual(['applied', 'applied']);
    expect(results[0]?.[0]?.product?.version).toBe(2);
  });

  it('merges changes to different fields and keeps the saved value of the same field', async () => {
    const id = await add();
    await push(
      sara,
      op('update', id, {
        changes: {
          name: { base: 'Fridge', value: 'From the tablet' },
          warrantyMonths: { base: 1, value: 24 },
        },
      }),
    );
    const [result] = await push(
      sara,
      op('update', id, {
        changes: {
          name: { base: 'Fridge', value: 'From the phone' },
          store: { base: null, value: 'Smart Buy' },
        },
      }),
    );
    expect(result).toMatchObject({
      status: 'conflict',
      conflicts: [{ field: 'name', yours: 'From the phone', saved: 'From the tablet' }],
      product: { name: 'From the tablet', store: 'Smart Buy', warrantyEndDate: '2028-01-31' },
    });
  });

  it('keeps a deletion, reports the lost change, and can restore the product', async () => {
    const id = await add();
    await push(sara, op('delete', id));
    const changes = { name: { base: 'Fridge', value: 'Mine' } };
    const [late] = await push(sara, op('update', id, { changes }));
    expect(late).toMatchObject({
      status: 'conflict',
      product: { name: 'Fridge', deletedAt: expect.any(String) as string },
    });
    const [, update] = await push(sara, op('restore', id), op('update', id, { changes }));
    expect(update).toMatchObject({
      status: 'applied',
      product: { name: 'Mine', deletedAt: null },
    });
  });

  it('rejects a bad operation without holding back the others', async () => {
    const id = randomUUID();
    const results = await push(
      sara,
      op('create', randomUUID(), { fields: { ...fields, name: ' ' } }),
      op('update', randomUUID(), { changes: { notes: { base: null, value: 'x' } } }),
      op('create', id, { fields }),
      op('update', id, { changes: { price: { base: 12500, value: 1 } } }),
    );
    expect(results.map((r) => r.code ?? r.status)).toEqual([
      'VALIDATION_ERROR',
      'NOT_FOUND',
      'applied',
      'VALIDATION_ERROR',
    ]);
    // Tells the device that the last product exists, and the first does not.
    expect(results.map((r) => r.product?.id ?? null)).toEqual([null, null, id, id]);
  });

  it("never shows or changes another user's product", async () => {
    const id = await add(omar, { name: 'Private' });
    const results = await push(
      sara,
      op('create', id, { fields }),
      op('update', id, { changes: { name: { base: 'Private', value: 'Mine' } } }),
      op('delete', id),
      op('restore', id),
    );
    expect(results.map((r) => [r.code, r.product])).toEqual([
      ['PRODUCT_EXISTS', null],
      ['NOT_FOUND', null],
      ['NOT_FOUND', null],
      ['NOT_FOUND', null],
    ]);
    expect((await pull(omar)).changes).toMatchObject([{ name: 'Private', version: 1 }]);
    expect((await pull(sara)).changes).toEqual([]);
  });

  it('accepts twenty operations with the longest notes, and no more', async () => {
    const notes = 'ن'.repeat(2000);
    const many = Array.from({ length: 20 }, () =>
      op('create', randomUUID(), { fields: { ...fields, notes } }),
    );
    expect(await push(sara, ...many)).toHaveLength(20);
    expect((await send(sara, [...many, many[0] ?? {}])).status).toBe(400);
    expect((await client.post('/v1/sync').send({ operations: many })).status).toBe(401);
  });
});

describe('pull', () => {
  it('returns only what changed after the cursor, page by page', async () => {
    const ids = [await add(), await add(), await add()];
    const first = await pull(sara, '?limit=2');
    expect(first.changes.map((p) => p.id)).toEqual(ids.slice(0, 2));
    expect(first.hasMore).toBe(true);
    const second = await pull(sara, `?limit=2&cursor=${first.cursor}`);
    expect(second.changes.map((p) => p.id)).toEqual(ids.slice(2));
    expect(second.hasMore).toBe(false);

    await push(sara, op('delete', ids[0] ?? ''));
    const third = await pull(sara, `?cursor=${second.cursor}`);
    expect(third.changes).toMatchObject([{ id: ids[0], deletedAt: expect.any(String) as string }]);
    const last = await pull(sara, `?cursor=${third.cursor}`);
    expect(last).toEqual({ changes: [], cursor: third.cursor, hasMore: false });
  });
});

describe('receipt images', () => {
  const image = (base: string | null, value: string | null) => ({
    changes: { receiptImageKey: { base, value } },
  });

  it("saves the user's own uploads only", async () => {
    const id = await add();
    const mine = await uploadKey();
    const theirs = await uploadKey(omar);
    const results = await push(
      sara,
      op('update', id, image(null, theirs)),
      op('update', id, image(null, mine)),
    );
    expect(results.map((r) => r.code ?? r.status)).toEqual(['IMAGE_NOT_FOUND', 'applied']);

    const link = (token: string, imageKey: string) =>
      client.post('/v1/receipts/link').set('Authorization', `Bearer ${token}`).send({ imageKey });
    expect((await link(sara, mine)).body.url).toBe(`https://images.example/${mine}`);
    expect((await link(omar, mine)).status).toBe(404);

    // Scanning deletes the image, so it is refused for one that belongs to a product.
    const scan = await client
      .post('/v1/receipts/scan')
      .set('Authorization', `Bearer ${sara}`)
      .send({ imageKey: mine });
    expect(scan.status).toBe(404);
    expect(storage.removed).toEqual([]);
  });

  it('deletes images a week after the last product stopped using them', async () => {
    const [used, replaced, unused] = [await uploadKey(), await uploadKey(), await uploadKey()];
    const id = await add(sara, { receiptImageKey: replaced });
    await push(sara, op('update', id, image(replaced, used)));

    expect(await deleteUnusedImages(storage)).toBe(0);
    const later = Date.now() + GRACE + 1000;
    expect(await deleteUnusedImages(storage, later)).toBe(2);
    expect(storage.removed.sort()).toEqual([replaced, unused].sort());

    await push(sara, op('delete', id));
    expect(await deleteUnusedImages(storage, later + GRACE)).toBe(1);
    expect(await ReceiptImageModel.countDocuments()).toBe(0);
  });
});

it('forgets the operations of a deleted account', async () => {
  await add();
  await client.delete('/v1/me').set('Authorization', `Bearer ${sara}`);
  expect(await SyncOperationModel.countDocuments()).toBe(0);
});
