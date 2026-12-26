import mongoose from 'mongoose';
import { UserModel } from '../../src/modules/users/user.model.js';
import { api, credentials, registration, useDatabase } from '../harness.js';

useDatabase();
afterEach(() => jest.restoreAllMocks());

describe('health', () => {
  it('is ok while the database answers', async () => {
    const res = await api().get('/health');
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: 'ok' });
  });

  it('returns 503 when the database is gone', async () => {
    jest.spyOn(mongoose.connection.db!, 'admin').mockImplementation(() => {
      throw new Error('connection lost');
    });
    const res = await api().get('/health');
    expect(res.status).toBe(503);
    expect(res.body.error.code).toBe('DATABASE_UNAVAILABLE');
  });
});

describe('error format', () => {
  it('covers unknown routes, broken JSON and oversized bodies', async () => {
    const client = api();
    const login = () => client.post('/v1/auth/login').set('Content-Type', 'application/json');
    const results = [
      await client.get('/nope'),
      await login().send('{"email":'),
      await login().send(JSON.stringify({ email: 'x'.repeat(200_000) })),
    ];
    expect(results.map((r) => [r.status, r.body.error.code] as [number, string])).toEqual([
      [404, 'NOT_FOUND'],
      [400, 'BAD_REQUEST'],
      [413, 'PAYLOAD_TOO_LARGE'],
    ]);
  });

  it('hides internal error messages', async () => {
    jest.spyOn(UserModel, 'findOne').mockImplementation(() => {
      throw new Error('internal detail');
    });
    const res = await api().post('/v1/auth/login').send(credentials);
    expect(res.status).toBe(500);
    expect(res.body.error.code).toBe('INTERNAL_ERROR');
    expect(res.text).not.toContain('internal detail');
  });
});

describe('headers', () => {
  it('sets strict security headers', async () => {
    const { headers } = await api().get('/health');
    expect(headers).toMatchObject({
      'content-security-policy': "default-src 'none';frame-ancestors 'none'",
      'x-frame-options': 'DENY',
      'x-content-type-options': 'nosniff',
      'strict-transport-security': expect.stringContaining('max-age='),
      'x-request-id': expect.any(String),
    });
    expect(headers).not.toHaveProperty('x-powered-by');
  });

  it('allows only configured browser origins', async () => {
    const client = api({ env: { CORS_ORIGINS: 'https://kafalati.example' } });
    const from = (origin: string) => client.get('/health').set('Origin', origin);
    expect((await from('https://kafalati.example')).headers['access-control-allow-origin']).toBe(
      'https://kafalati.example',
    );
    expect((await from('https://evil.example')).headers).not.toHaveProperty(
      'access-control-allow-origin',
    );
  });
});

describe('logs', () => {
  it('never contain passwords, tokens, emails or query strings', async () => {
    let logs = '';
    const client = api({ logs: { write: (line: string) => void (logs += line) } });
    const { tokens } = (await client.post('/v1/auth/register').send(registration)).body;
    await client.get('/v1/me?search=private').set('Authorization', `Bearer ${tokens.accessToken}`);
    await client.post('/v1/auth/refresh').send({ refreshToken: tokens.refreshToken });
    await client.post('/v1/auth/refresh').send({ refreshToken: tokens.refreshToken });
    await client
      .post('/v1/auth/login')
      .set('Content-Type', 'application/json')
      .send(`{"password":"${credentials.password}"`);

    expect(logs).toContain('/v1/auth/register');
    expect(logs).toContain('session revoked');
    for (const secret of [
      credentials.password,
      credentials.email,
      registration.fullName,
      registration.phone,
      tokens.accessToken,
      tokens.refreshToken,
      'private',
    ]) {
      expect(logs).not.toContain(secret);
    }
  });
});
