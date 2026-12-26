import { randomUUID } from 'node:crypto';
import { SessionModel } from '../../src/modules/auth/session.model.js';
import { ProductModel } from '../../src/modules/products/product.model.js';
import { UserModel } from '../../src/modules/users/user.model.js';
import { api, signUp, useDatabase } from '../harness.js';

useDatabase();

type Method = 'get' | 'post' | 'patch' | 'delete';
let client: ReturnType<typeof api>;
let sara: string;
let omar: string;
beforeEach(async () => {
  client = api();
  sara = (await signUp(client)).tokens.accessToken;
  omar = (await signUp(client, 'omar@example.com')).tokens.accessToken;
});

const as = (token: string, method: Method, path: string) =>
  client[method](`/v1${path}`).set('Authorization', `Bearer ${token}`);

const input = (overrides: object = {}) => ({
  id: randomUUID(),
  name: 'Fridge',
  purchaseDate: '2026-01-31',
  warrantyMonths: 12,
  ...overrides,
});
async function add(token: string, overrides: object = {}) {
  const res = await as(token, 'post', '/products').send(input(overrides));
  expect(res.status).toBe(201);
  return res.body as { id: string; name: string };
}

describe('create', () => {
  it('fills in defaults and works out the warranty end', async () => {
    const body = input({ warrantyMonths: 1, price: 12500 });
    const res = await as(sara, 'post', '/products').send(body);
    expect(res.status).toBe(201);
    expect(res.body).toEqual({
      ...body,
      category: 'other',
      store: null,
      currency: 'JOD',
      serialNumber: null,
      notes: null,
      receiptImageKey: null,
      warrantyEndDate: '2026-02-28',
      version: 1,
      createdAt: expect.any(String),
      updatedAt: expect.any(String),
    });
  });

  it('rejects an ID that is already used', async () => {
    const { id } = await add(sara);
    const res = await as(sara, 'post', '/products').send(input({ id }));
    expect(res.status).toBe(409);
    expect(res.body.error.code).toBe('PRODUCT_EXISTS');
  });

  it.each([
    ['a fractional price', { price: 12.5 }],
    ['an impossible date', { purchaseDate: '2026-02-30' }],
    ['a timestamp as a date', { purchaseDate: '2026-02-01T00:00:00Z' }],
    ['a blank name', { name: '   ' }],
    ['another owner', { userId: randomUUID() }],
    ['an image key chosen by the client', { receiptImageKey: 'someone/else.jpg' }],
  ])('rejects %s', async (_name, overrides) => {
    const res = await as(sara, 'post', '/products').send(input(overrides));
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('VALIDATION_ERROR');
  });
});

describe('update', () => {
  it('changes only the sent fields and recalculates the warranty end', async () => {
    const { id } = await add(sara, { store: 'City Mall', price: 1000 });
    const res = await as(sara, 'patch', `/products/${id}`).send({ warrantyMonths: 24 });
    expect(res.status).toBe(200);
    expect(res.body).toMatchObject({
      store: 'City Mall',
      price: 1000,
      warrantyEndDate: '2028-01-31',
      version: 2,
    });
  });

  it('can clear an optional field, but rejects an empty change', async () => {
    const { id } = await add(sara, { store: 'City Mall' });
    const cleared = await as(sara, 'patch', `/products/${id}`).send({ store: null });
    expect(cleared.body.store).toBeNull();
    expect((await as(sara, 'patch', `/products/${id}`).send({})).status).toBe(400);
  });
});

describe('delete', () => {
  it('hides the product but keeps its record for sync', async () => {
    const { id } = await add(sara);
    expect((await as(sara, 'delete', `/products/${id}`)).status).toBe(204);
    expect((await as(sara, 'get', `/products/${id}`)).status).toBe(404);
    expect((await as(sara, 'patch', `/products/${id}`).send({ name: 'x' })).status).toBe(404);
    expect((await as(sara, 'delete', `/products/${id}`)).status).toBe(404);
    expect((await as(sara, 'get', '/products')).body.items).toEqual([]);

    const record = await ProductModel.findById(id).lean();
    expect(record).toMatchObject({ deletedAt: expect.any(Date), version: 2, syncSeq: 2 });
  });
});

describe('access between users', () => {
  it("returns 404 for another user's product and leaves it unchanged", async () => {
    const { id } = await add(sara);
    const results = [
      await as(omar, 'get', `/products/${id}`),
      await as(omar, 'patch', `/products/${id}`).send({ name: 'Mine now' }),
      await as(omar, 'delete', `/products/${id}`),
    ];
    expect(results.map((r) => r.status)).toEqual([404, 404, 404]);
    expect((await as(omar, 'get', '/products')).body.items).toEqual([]);
    expect((await as(sara, 'get', `/products/${id}`)).body.name).toBe('Fridge');
  });

  it('requires sign-in', async () => {
    expect((await client.get('/v1/products')).status).toBe(401);
    expect((await client.post('/v1/products').send(input())).status).toBe(401);
  });
});

describe('list', () => {
  const list = (query: object) => as(sara, 'get', '/products').query(query);
  const names = (body: { items: { name: string }[] }) => body.items.map((p) => p.name);

  it('pages by nearest warranty end without gaps or repeats, even with equal dates', async () => {
    const added = [];
    for (const purchaseDate of ['2026-03-01', '2026-01-01', '2026-02-01', '2026-02-01']) {
      added.push(await add(sara, { purchaseDate }));
    }
    await add(omar);

    const seen: { id: string; warrantyEndDate: string }[] = [];
    let cursor: string | undefined;
    do {
      const { body } = await list({ limit: 1, cursor });
      seen.push(...body.items);
      cursor = body.nextCursor ?? undefined;
    } while (cursor);

    const dates = seen.map((p) => p.warrantyEndDate);
    expect(dates).toEqual([...dates].sort());
    expect(seen.map((p) => p.id).sort()).toEqual(added.map((p) => p.id).sort());
  });

  it('rejects a broken cursor', async () => {
    const res = await list({ cursor: 'nonsense' });
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('INVALID_CURSOR');
  });

  it('puts the 0 and 30 day limits in "soon"', async () => {
    const months = { warrantyMonths: 1 };
    await add(sara, { ...months, name: 'yesterday', purchaseDate: '2026-05-14' });
    await add(sara, { ...months, name: 'today', purchaseDate: '2026-05-15' });
    await add(sara, { ...months, name: 'day 30', purchaseDate: '2026-06-15' });
    await add(sara, { ...months, name: 'day 31', purchaseDate: '2026-06-16' });
    const at = async (status: string) => names((await list({ status, today: '2026-06-15' })).body);

    expect(await at('expired')).toEqual(['yesterday']);
    expect(await at('soon')).toEqual(['today', 'day 30']);
    expect(await at('valid')).toEqual(['day 31']);
  });

  it('searches name, store and serial number, taking symbols literally', async () => {
    await add(sara, { name: 'ثلاجة سامسونج', purchaseDate: '2026-01-01' });
    await add(sara, { name: 'Phone', store: 'Smart (Buy)', purchaseDate: '2026-01-02' });
    await add(sara, { name: 'Laptop', serialNumber: 'SN-77', purchaseDate: '2026-01-03' });

    expect(names((await list({ search: 'سامسونج' })).body)).toEqual(['ثلاجة سامسونج']);
    expect(names((await list({ search: 'smart (' })).body)).toEqual(['Phone']);
    expect(names((await list({ search: 'sn-77' })).body)).toEqual(['Laptop']);
    expect(names((await list({ search: '.*' })).body)).toEqual([]);
  });

  it('accepts only plain text as a search', async () => {
    const res = await client
      .get('/v1/products?search[$ne]=x&status[$ne]=valid')
      .set('Authorization', `Bearer ${sara}`);
    expect(res.status).toBe(200);
    expect((await list({ status: 'unknown' })).status).toBe(400);
  });
});

it('gives parallel writes by one user different, gapless sync numbers', async () => {
  await Promise.all(Array.from({ length: 8 }, () => add(sara)));
  const numbers = (await ProductModel.find().lean()).map((p) => p.syncSeq);
  expect(numbers.sort((a, b) => a - b)).toEqual([1, 2, 3, 4, 5, 6, 7, 8]);
});

it('deleting an account removes all of its data and nobody else’s', async () => {
  await add(sara);
  await add(omar);
  expect((await as(sara, 'delete', '/me')).status).toBe(204);

  expect((await as(sara, 'get', '/me')).status).toBe(401);
  expect((await as(omar, 'get', '/products')).body.items).toHaveLength(1);
  expect(await UserModel.countDocuments()).toBe(1);
  expect(await SessionModel.countDocuments()).toBe(1);
  expect(await ProductModel.countDocuments()).toBe(1);
});
