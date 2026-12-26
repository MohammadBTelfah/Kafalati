import sharp from 'sharp';
import { PhotoModel } from '../../src/modules/users/photo.model.js';
import { api, signUp, useDatabase } from '../harness.js';

useDatabase();

const create = { width: 900, height: 600, channels: 3, background: '#ff8a5b' } as const;
const jpeg = () =>
  sharp({ create })
    .jpeg()
    .withExif({ IFD0: { Copyright: 'secret-note' } })
    .toBuffer();

async function setup() {
  const client = api();
  const { tokens } = await signUp(client);
  const auth = `Bearer ${tokens.accessToken}`;
  const url = '/v1/me/photo';
  return {
    client,
    me: () => client.get('/v1/me').set('Authorization', auth),
    get: () => client.get(url).set('Authorization', auth),
    remove: () => client.delete(url).set('Authorization', auth),
    put: (file: Buffer | string, type = 'image/jpeg') =>
      client.put(url).set('Authorization', auth).set('Content-Type', type).send(file),
  };
}

describe('profile photo', () => {
  it('is saved as a small square JPEG without metadata', async () => {
    const { put, get, me } = await setup();
    const file = await jpeg();
    expect(file.includes('secret-note')).toBe(true);

    const saved = await put(file);
    expect(saved.status).toBe(200);
    expect(saved.body.photoVersion).toEqual(expect.any(String));
    expect((await me()).body).toEqual(saved.body);

    const photo = await get();
    expect(photo.headers['content-type']).toBe('image/jpeg');
    expect(photo.headers['cache-control']).toBe('private, no-cache');
    const data = photo.body as Buffer;
    expect(await sharp(data).metadata()).toMatchObject({ format: 'jpeg', width: 512, height: 512 });
    expect(data.includes('secret-note')).toBe(false);
  });

  it.each(['png', 'webp'] as const)('accepts %s and replaces the old photo', async (format) => {
    const { put } = await setup();
    const first = await put(await jpeg());
    const second = await put(
      await sharp({ create }).toFormat(format).toBuffer(),
      `image/${format}`,
    );
    expect(second.status).toBe(200);
    expect(second.body.photoVersion).not.toBe(first.body.photoVersion);
    expect(await PhotoModel.countDocuments()).toBe(1);
  });

  it.each([
    ['an SVG called a PNG', () => Buffer.from('<svg xmlns="http://www.w3.org/2000/svg"/>')],
    ['a damaged JPEG', () => Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3])],
    ['an empty file', () => Buffer.alloc(0)],
  ])('rejects %s', async (_name, file) => {
    const { put } = await setup();
    const res = await put(file(), 'image/png');
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('INVALID_PHOTO');
    expect(await PhotoModel.countDocuments()).toBe(0);
  });

  it('rejects other types and files over 2 MB', async () => {
    const { put } = await setup();
    expect((await put('{}', 'application/json')).status).toBe(415);
    expect((await put(Buffer.alloc(2 * 1024 * 1024 + 1))).status).toBe(413);
  });

  it('needs a signed-in user and only ever shows their own photo', async () => {
    const { client, put } = await setup();
    await put(await jpeg());
    expect((await client.get('/v1/me/photo')).status).toBe(401);
    const other = await signUp(client, 'omar@example.com');
    const res = await client
      .get('/v1/me/photo')
      .set('Authorization', `Bearer ${other.tokens.accessToken}`);
    expect(res.status).toBe(404);
  });

  it('can be removed', async () => {
    const { put, remove, get, me } = await setup();
    await put(await jpeg());
    expect((await remove()).status).toBe(204);
    expect((await get()).status).toBe(404);
    expect((await me()).body.photoVersion).toBeNull();
  });

  it('goes away with the account', async () => {
    const { client, put } = await setup();
    const { tokens } = await signUp(client, 'omar@example.com');
    const auth = `Bearer ${tokens.accessToken}`;
    await put(await jpeg());
    await client
      .put('/v1/me/photo')
      .set('Authorization', auth)
      .set('Content-Type', 'image/jpeg')
      .send(await jpeg());
    expect(await PhotoModel.countDocuments()).toBe(2);
    await client.delete('/v1/me').set('Authorization', auth);
    expect(await PhotoModel.countDocuments()).toBe(1);
  });
});
