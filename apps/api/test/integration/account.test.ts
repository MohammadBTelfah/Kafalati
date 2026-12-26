import { UserModel } from '../../src/modules/users/user.model.js';
import { api, credentials, signUp, useDatabase } from '../harness.js';

useDatabase();

const newPassword = 'a different passphrase';

async function setup() {
  const client = api();
  const { tokens } = await signUp(client);
  const auth = `Bearer ${tokens.accessToken}`;
  return {
    client,
    me: () => client.get('/v1/me').set('Authorization', auth),
    patch: (body: object) => client.patch('/v1/me').set('Authorization', auth).send(body),
    change: (body: object) =>
      client.post('/v1/auth/password').set('Authorization', auth).send(body),
    login: (password: string) => client.post('/v1/auth/login').send({ ...credentials, password }),
  };
}

describe('profile', () => {
  it('changes the name and phone, one or both', async () => {
    const { patch, me } = await setup();
    const renamed = await patch({ fullName: '  سارة   خالد ' });
    expect(renamed.status).toBe(200);
    expect(renamed.body).toMatchObject({ fullName: 'سارة خالد', phone: '+962790000000' });
    await patch({ phone: '+966500000000' });
    expect((await me()).body).toMatchObject({ fullName: 'سارة خالد', phone: '+966500000000' });
  });

  it.each([
    {},
    { fullName: '<b>x</b>' },
    { fullName: { $ne: 1 } },
    { phone: '0790000000' },
    { email: 'other@example.com' },
  ])('refuses %j', async (body) => {
    const { patch } = await setup();
    const res = await patch(body);
    expect(res.status).toBe(400);
    expect(res.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('never writes fields that are not in the schema', async () => {
    const { patch } = await setup();
    await patch({ fullName: 'سارة خالد', passwordHash: 'x', syncSeq: 99, email: 'x@example.com' });
    const user = await UserModel.findOne().select('+passwordHash').lean();
    expect(user).toMatchObject({ email: credentials.email, syncSeq: 0 });
    expect(user?.passwordHash).toMatch(/^\$argon2id\$/);
  });

  it('needs a session', async () => {
    const client = api();
    expect((await client.patch('/v1/me').send({ fullName: 'سارة' })).status).toBe(401);
    expect((await client.post('/v1/auth/password').send({})).status).toBe(401);
  });
});

describe('changing the password', () => {
  it('works, and signs out every other device', async () => {
    const { change, login, me, client } = await setup();
    const other = await login(credentials.password);
    const res = await change({ currentPassword: credentials.password, newPassword });
    expect(res.status).toBe(204);

    expect((await me()).status).toBe(200);
    const { accessToken, refreshToken } = other.body.tokens;
    expect((await client.get('/v1/me').set('Authorization', `Bearer ${accessToken}`)).status).toBe(
      401,
    );
    expect((await client.post('/v1/auth/refresh').send({ refreshToken })).status).toBe(401);
    expect((await login(credentials.password)).status).toBe(401);
    expect((await login(newPassword)).status).toBe(200);
  });

  it('needs the right current password, and keeps the session', async () => {
    const { change, login, me } = await setup();
    const res = await change({ currentPassword: 'not the password', newPassword });
    expect(res.status).toBe(403);
    expect(res.body.error.code).toBe('WRONG_PASSWORD');
    expect((await me()).status).toBe(200);
    expect((await login(credentials.password)).status).toBe(200);
  });

  it('refuses a short or unchanged password', async () => {
    const { change } = await setup();
    const currentPassword = credentials.password;
    expect((await change({ currentPassword, newPassword: 'short' })).status).toBe(400);
    expect((await change({ currentPassword, newPassword: currentPassword })).status).toBe(400);
  });

  it('limits guesses', async () => {
    const { change } = await setup();
    const guess = () => change({ currentPassword: 'x', newPassword });
    for (let i = 0; i < 10; i++) expect((await guess()).status).toBe(403);
    expect((await guess()).status).toBe(429);
  });
});
