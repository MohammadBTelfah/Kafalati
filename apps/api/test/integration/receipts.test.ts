import { AppError } from '../../src/http/errors.js';
import { mockOcr } from '../../src/modules/receipts/ocr.js';
import { FakeStorage } from '../fake-storage.js';
import { api, signUp, useDatabase } from '../harness.js';

useDatabase();

async function setup(logs?: { write: (line: string) => void }) {
  const storage = new FakeStorage();
  const client = api({ receipts: { storage, ocr: mockOcr }, ...(logs && { logs }) });
  const { user, tokens } = await signUp(client);
  const auth = `Bearer ${tokens.accessToken}`;
  const post = (path: string, body?: object, token = auth) =>
    client.post(path).set('Authorization', token).send(body);
  return { storage, client, user, auth, post };
}

describe('receipts', () => {
  it('signs an upload, reads it once and deletes it', async () => {
    const { storage, user, post } = await setup();
    const signed = await post('/v1/uploads/sign');
    expect(signed.status).toBe(201);
    const { imageKey } = signed.body as { imageKey: string };
    expect(imageKey.startsWith(`receipts/${user.id}/`)).toBe(true);
    expect(signed.body.fields).toEqual({ public_id: imageKey });

    const scan = await post('/v1/receipts/scan', { imageKey });
    expect(scan.status).toBe(200);
    expect(scan.body).toMatchObject({
      sample: true,
      fields: { price: { value: 485500 }, warrantyMonths: { value: 24 } },
    });

    expect(storage.removed).toEqual([imageKey]);
  });

  it("hides other users' images", async () => {
    const { storage, client, post } = await setup();
    const { imageKey } = (await post('/v1/uploads/sign')).body as { imageKey: string };
    const other = await signUp(client, 'omar@example.com');
    const token = `Bearer ${other.tokens.accessToken}`;
    const res = await post('/v1/receipts/scan', { imageKey }, token);
    expect([res.status, res.body.error.code]).toEqual([404, 'NOT_FOUND']);
    expect(storage.removed).toEqual([]);
  });

  it('checks the session and the key', async () => {
    const { client, user, post } = await setup();
    expect((await client.post('/v1/uploads/sign')).status).toBe(401);
    expect((await client.post('/v1/receipts/scan')).status).toBe(401);
    for (const imageKey of ['', `receipts/${user.id}/../x`, 'https://evil.example/a.jpg', 5]) {
      expect((await post('/v1/receipts/scan', { imageKey })).status).toBe(400);
    }
  });

  it('deletes the image even when reading fails', async () => {
    const storage = new FakeStorage();
    const read = () => Promise.reject(new AppError(503, 'OCR_UNAVAILABLE', 'off'));
    const client = api({ receipts: { storage, ocr: { sample: false, read } } });
    const { tokens } = await signUp(client);
    const auth = `Bearer ${tokens.accessToken}`;
    const signed = await client.post('/v1/uploads/sign').set('Authorization', auth);
    const { imageKey } = signed.body as { imageKey: string };
    const res = await client
      .post('/v1/receipts/scan')
      .set('Authorization', auth)
      .send({ imageKey });
    expect([res.status, res.body.error.code]).toEqual([503, 'OCR_UNAVAILABLE']);
    expect(storage.removed).toEqual([imageKey]);
  });

  it('limits scans for each user, not each address', async () => {
    const { client, post } = await setup();
    const { imageKey } = (await post('/v1/uploads/sign')).body as { imageKey: string };
    for (let i = 0; i < 20; i++) await post('/v1/receipts/scan', { imageKey });
    expect((await post('/v1/receipts/scan', { imageKey })).status).toBe(429);

    const other = await signUp(client, 'omar@example.com');
    const token = `Bearer ${other.tokens.accessToken}`;
    const key = (await post('/v1/uploads/sign', undefined, token)).body.imageKey as string;
    expect((await post('/v1/receipts/scan', { imageKey: key }, token)).status).toBe(200);
  });

  it('never logs the text of a receipt', async () => {
    let logs = '';
    const { post } = await setup({ write: (line) => (logs += line) });
    const { imageKey } = (await post('/v1/uploads/sign')).body as { imageKey: string };
    await post('/v1/receipts/scan', { imageKey });
    expect(logs).toContain('/v1/receipts/scan');
    expect(logs).not.toContain('RS68A8820S9');
  });

  it('works without storage, except for receipts', async () => {
    const client = api();
    const { tokens } = await signUp(client);
    const res = await client
      .post('/v1/uploads/sign')
      .set('Authorization', `Bearer ${tokens.accessToken}`);
    expect([res.status, res.body.error.code]).toEqual([503, 'STORAGE_UNAVAILABLE']);
  });

  it('deletes the images with the account, or keeps both', async () => {
    const { storage, client, user, auth } = await setup();
    storage.down = true;
    expect((await client.delete('/v1/me').set('Authorization', auth)).status).toBe(503);
    expect((await client.get('/v1/me').set('Authorization', auth)).status).toBe(200);

    storage.down = false;
    expect((await client.delete('/v1/me').set('Authorization', auth)).status).toBe(204);
    expect(storage.removed).toEqual([user.id]);
  });
});
