import { randomUUID } from 'node:crypto';
import { createTokenService } from '../../src/modules/auth/tokens.js';

const service = createTokenService({ access: 'a'.repeat(32), refresh: 'b'.repeat(32) });
const claims = { userId: randomUUID(), sessionId: randomUUID() };

afterEach(() => jest.useRealTimers());

describe('token service', () => {
  it('reads back the claims it signed', async () => {
    expect(await service.access.verify(await service.access.sign(claims))).toEqual(claims);
  });

  it('never accepts one kind of token as the other, even with equal secrets', async () => {
    const same = createTokenService({ access: 'a'.repeat(32), refresh: 'a'.repeat(32) });
    expect(await same.access.verify(await same.refresh.sign(claims))).toBeNull();
    expect(await same.refresh.verify(await same.access.sign(claims))).toBeNull();
  });

  it('rejects tokens signed with another secret, unsigned tokens and garbage', async () => {
    const other = createTokenService({ access: 'c'.repeat(32), refresh: 'd'.repeat(32) });
    const [, payload] = (await service.access.sign(claims)).split('.');
    const none = Buffer.from('{"alg":"none"}').toString('base64url');
    expect(await service.access.verify(await other.access.sign(claims))).toBeNull();
    expect(await service.access.verify(`${none}.${payload}.`)).toBeNull();
    expect(await service.access.verify('garbage')).toBeNull();
  });

  it('expires access tokens after 15 minutes', async () => {
    jest.useFakeTimers({ now: new Date('2026-01-01T00:00:00Z'), doNotFake: ['nextTick'] });
    const token = await service.access.sign(claims);
    jest.setSystemTime(new Date('2026-01-01T00:14:59Z'));
    expect(await service.access.verify(token)).toEqual(claims);
    jest.setSystemTime(new Date('2026-01-01T00:15:01Z'));
    expect(await service.access.verify(token)).toBeNull();
  });
});
