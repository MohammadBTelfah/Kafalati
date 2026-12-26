import { SessionModel } from '../../src/modules/auth/session.model.js';
import { createTokenService } from '../../src/modules/auth/tokens.js';
import { UserModel } from '../../src/modules/users/user.model.js';
import {
  accessSecret,
  api,
  credentials,
  refreshSecret,
  registration,
  signUp as register,
  useDatabase,
} from '../harness.js';

useDatabase();

type Client = ReturnType<typeof api>;
let client: Client;
beforeEach(() => {
  client = api();
});

const signUp = (email?: string) => register(client, email);
const me = (accessToken: string) =>
  client.get('/v1/me').set('Authorization', `Bearer ${accessToken}`);
const refresh = (refreshToken: string) => client.post('/v1/auth/refresh').send({ refreshToken });

describe('register', () => {
  it('creates an account that can call the API at once', async () => {
    const { user, tokens } = await signUp();
    const res = await me(tokens.accessToken);
    expect(res.status).toBe(200);
    expect(res.body).toEqual({
      id: user.id,
      email: registration.email,
      fullName: registration.fullName,
      phone: registration.phone,
      photoVersion: null,
      createdAt: expect.any(String),
    });
  });

  it('stores an argon2id hash and never the password or the raw refresh token', async () => {
    const { tokens } = await signUp();
    const user = await UserModel.findOne().select('+passwordHash').lean();
    const session = await SessionModel.findOne().lean();
    expect(user?.passwordHash).toMatch(/^\$argon2id\$/);
    expect(session?.refreshTokenHash).toMatch(/^[0-9a-f]{64}$/);
    expect(JSON.stringify(session)).not.toContain(tokens.refreshToken);
  });

  it('treats emails as case-insensitive and rejects duplicates', async () => {
    await signUp();
    const res = await client
      .post('/v1/auth/register')
      .send({ ...registration, email: ' SARA@Example.com ' });
    expect(res.status).toBe(409);
    expect(res.body.error.code).toBe('EMAIL_TAKEN');
  });

  it('creates one account when the same email registers twice in parallel', async () => {
    const results = await Promise.all(
      [1, 2].map(() => client.post('/v1/auth/register').send(registration)),
    );
    expect(results.map((r) => r.status).sort()).toEqual([201, 409]);
    expect(await UserModel.countDocuments()).toBe(1);
  });

  it('reports each invalid field', async () => {
    const res = await client
      .post('/v1/auth/register')
      .send({ fullName: '<b>', phone: '0790000000', email: 'nope', password: 'short' });
    expect(res.status).toBe(400);
    expect(res.body).toEqual({
      error: {
        code: 'VALIDATION_ERROR',
        message: expect.any(String),
        details: [
          { path: 'fullName', message: expect.any(String) },
          { path: 'phone', message: expect.any(String) },
          { path: 'email', message: expect.any(String) },
          { path: 'password', message: expect.any(String) },
        ],
      },
    });
  });
});

describe('login', () => {
  it('signs in with the right password', async () => {
    const { user } = await signUp();
    const res = await client.post('/v1/auth/login').send(credentials);
    expect(res.status).toBe(200);
    expect(res.body.user.id).toBe(user.id);
    expect(res.headers['cache-control']).toBe('no-store');
  });

  it('answers the same for a wrong password and an unknown email', async () => {
    await signUp();
    const wrong = await client
      .post('/v1/auth/login')
      .send({ ...credentials, password: 'wrong password' });
    const unknown = await client
      .post('/v1/auth/login')
      .send({ ...credentials, email: 'nobody@example.com' });
    expect(wrong.status).toBe(401);
    expect(wrong.body.error.code).toBe('INVALID_CREDENTIALS');
    expect(unknown.status).toBe(wrong.status);
    expect(unknown.body).toEqual(wrong.body);
  });

  it('rejects query operators in place of values', async () => {
    await signUp();
    const res = await client
      .post('/v1/auth/login')
      .send({ email: { $gt: '' }, password: { $gt: '' } });
    expect(res.status).toBe(400);
  });

  it('is rate limited after 10 attempts', async () => {
    const attempt = () => client.post('/v1/auth/login').send({ email: 'x', password: 'y' });
    for (let i = 0; i < 10; i++) expect((await attempt()).status).toBe(400);
    const res = await attempt();
    expect(res.status).toBe(429);
    expect(res.body.error).toEqual({
      code: 'RATE_LIMITED',
      message: expect.any(String),
      details: null,
    });
    expect(res.headers).toHaveProperty('retry-after');
  });
});

describe('refresh', () => {
  it('rotates the refresh token within one session', async () => {
    const { tokens } = await signUp();
    const first = await refresh(tokens.refreshToken);
    expect(first.status).toBe(200);
    expect(first.body.refreshToken).not.toBe(tokens.refreshToken);
    expect((await me(first.body.accessToken)).status).toBe(200);
    expect((await refresh(first.body.refreshToken)).status).toBe(200);
    expect(await SessionModel.countDocuments()).toBe(1);
  });

  it('revokes the whole session family when an old token is reused', async () => {
    const { tokens } = await signUp();
    const next = (await refresh(tokens.refreshToken)).body;

    const reused = await refresh(tokens.refreshToken);
    expect(reused.status).toBe(401);
    expect(reused.body.error.code).toBe('INVALID_REFRESH_TOKEN');
    expect((await refresh(next.refreshToken)).status).toBe(401);
    expect((await me(next.accessToken)).status).toBe(401);
  });

  it('leaves other sessions and other users signed in after reuse', async () => {
    const { tokens } = await signUp();
    const otherDevice = (await client.post('/v1/auth/login').send(credentials)).body.tokens;
    const otherUser = (await signUp('omar@example.com')).tokens;
    await refresh(tokens.refreshToken);
    await refresh(tokens.refreshToken);

    expect((await me(tokens.accessToken)).status).toBe(401);
    expect((await refresh(otherDevice.refreshToken)).status).toBe(200);
    expect((await refresh(otherUser.refreshToken)).status).toBe(200);
  });

  it('lets only one of two parallel calls use a token', async () => {
    const { tokens } = await signUp();
    const results = await Promise.all([1, 2].map(() => refresh(tokens.refreshToken)));
    expect(results.map((r) => r.status).sort()).toEqual([200, 401]);
  });

  it('rejects an access token, and a forged token does not end the session', async () => {
    const { user, tokens } = await signUp();
    const session = await SessionModel.findOne().lean();
    const forger = createTokenService({ access: accessSecret, refresh: 'f'.repeat(32) });
    const forged = await forger.refresh.sign({ userId: user.id, sessionId: session!._id });

    expect((await refresh(tokens.accessToken)).status).toBe(401);
    expect((await refresh(forged)).status).toBe(401);
    expect((await refresh(tokens.refreshToken)).status).toBe(200);
  });

  it("cannot be combined with another user's session", async () => {
    const { tokens } = await signUp();
    const other = await signUp('omar@example.com');
    const session = await SessionModel.findOne({ userId: { $ne: other.user.id } }).lean();
    const signer = createTokenService({ access: accessSecret, refresh: refreshSecret });
    const mixed = await signer.access.sign({ userId: other.user.id, sessionId: session!._id });
    expect((await me(mixed)).status).toBe(401);
    expect((await me(tokens.accessToken)).status).toBe(200);
  });
});

describe('logout', () => {
  it('ends the session at once and can be repeated', async () => {
    const { tokens } = await signUp();
    const logout = () => client.post('/v1/auth/logout').send({ refreshToken: tokens.refreshToken });
    expect((await logout()).status).toBe(204);
    expect((await me(tokens.accessToken)).status).toBe(401);
    expect((await refresh(tokens.refreshToken)).status).toBe(401);
    expect((await logout()).status).toBe(204);
  });
});

describe('authentication', () => {
  it.each([undefined, 'Bearer', 'Bearer garbage', 'Basic abc'])('rejects %s', async (header) => {
    const req = client.get('/v1/me');
    if (header) void req.set('Authorization', header);
    const res = await req;
    expect(res.status).toBe(401);
    expect(res.body.error.code).toBe('UNAUTHENTICATED');
  });

  it('rejects a refresh token used as an access token', async () => {
    const { tokens } = await signUp();
    expect((await me(tokens.refreshToken)).status).toBe(401);
  });
});
