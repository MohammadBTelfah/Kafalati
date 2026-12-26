import { createHash, randomUUID } from 'node:crypto';
import { SignJWT, jwtVerify } from 'jose';
import { z } from 'zod';

export const ACCESS_TOKEN_SECONDS = 15 * 60;
export const REFRESH_TOKEN_SECONDS = 30 * 24 * 60 * 60;

const ISSUER = 'kafalati-api';
const claimsSchema = z.object({ sub: z.uuid(), sid: z.uuid() });

export interface TokenClaims {
  userId: string;
  sessionId: string;
}

export const hashToken = (token: string) => createHash('sha256').update(token).digest('hex');

function tokenKind(audience: string, secret: string, lifetimeSeconds: number) {
  const key = new TextEncoder().encode(secret);
  return {
    sign({ userId, sessionId }: TokenClaims): Promise<string> {
      const now = Math.floor(Date.now() / 1000);
      return new SignJWT({ sid: sessionId })
        .setProtectedHeader({ alg: 'HS256' })
        .setIssuer(ISSUER)
        .setAudience(audience)
        .setSubject(userId)
        .setJti(randomUUID())
        .setIssuedAt(now)
        .setExpirationTime(now + lifetimeSeconds)
        .sign(key);
    },
    /** Returns null for any token that is malformed, forged, expired or of another kind. */
    async verify(token: string): Promise<TokenClaims | null> {
      try {
        const { payload } = await jwtVerify(token, key, {
          issuer: ISSUER,
          audience,
          algorithms: ['HS256'],
        });
        const { sub, sid } = claimsSchema.parse(payload);
        return { userId: sub, sessionId: sid };
      } catch {
        return null;
      }
    },
  };
}

export function createTokenService(secrets: { access: string; refresh: string }) {
  return {
    access: tokenKind('access', secrets.access, ACCESS_TOKEN_SECONDS),
    refresh: tokenKind('refresh', secrets.refresh, REFRESH_TOKEN_SECONDS),
  };
}

export type TokenService = ReturnType<typeof createTokenService>;
