import { loadConfig } from '../../src/config/env.js';

const valid = {
  MONGODB_URI: 'mongodb://localhost/kafalati',
  JWT_ACCESS_SECRET: 'a'.repeat(32),
  JWT_REFRESH_SECRET: 'b'.repeat(32),
};

describe('loadConfig', () => {
  it('applies defaults', () => {
    expect(loadConfig(valid)).toMatchObject({ PORT: 4000, CORS_ORIGINS: [], TRUST_PROXY_HOPS: 0 });
  });

  it('parses a list of CORS origins', () => {
    const config = loadConfig({ ...valid, CORS_ORIGINS: 'https://a.example, https://b.example' });
    expect(config.CORS_ORIGINS).toEqual(['https://a.example', 'https://b.example']);
  });

  it.each([
    ['a missing secret', { JWT_ACCESS_SECRET: undefined }, 'JWT_ACCESS_SECRET'],
    ['a short secret', { JWT_ACCESS_SECRET: 'short' }, 'JWT_ACCESS_SECRET'],
    ['equal secrets', { JWT_REFRESH_SECRET: 'a'.repeat(32) }, 'JWT_REFRESH_SECRET'],
    ['only a part of Cloudinary', { CLOUDINARY_API_KEY: '1' }, 'CLOUDINARY'],
    ['OCR without Cloudinary', { OCR_PROVIDER: 'cloudinary' }, 'CLOUDINARY'],
    ['a wildcard origin', { CORS_ORIGINS: '*' }, 'CORS_ORIGINS'],
  ])('rejects %s', (_name, override, field) => {
    expect(() => loadConfig({ ...valid, ...override })).toThrow(field);
  });

  it('does not reveal secret values in the error', () => {
    expect(() => loadConfig({ ...valid, JWT_ACCESS_SECRET: 'hunter2' })).toThrow(
      expect.objectContaining({ message: expect.not.stringContaining('hunter2') }),
    );
  });
});
