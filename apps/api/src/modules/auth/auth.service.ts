import { randomUUID } from 'node:crypto';
import mongoose from 'mongoose';
import type { Logger } from 'pino';
import { AppError, conflict, isDuplicateKey, unauthorized } from '../../http/errors.js';
import { UserModel } from '../users/user.model.js';
import { toUserDto } from '../users/users.service.js';
import type {
  AuthResponse,
  Credentials,
  PasswordChange,
  Registration,
  Tokens,
} from './auth.schema.js';
import { hashPassword, verifyPassword } from './password.js';
import { SessionModel } from './session.model.js';
import {
  ACCESS_TOKEN_SECONDS,
  REFRESH_TOKEN_SECONDS,
  hashToken,
  type TokenClaims,
  type TokenService,
} from './tokens.js';

const refreshExpiry = () => new Date(Date.now() + REFRESH_TOKEN_SECONDS * 1000);
const invalidRefreshToken = () =>
  unauthorized('INVALID_REFRESH_TOKEN', 'Session has ended, sign in again');

export function createAuthService(tokenService: TokenService, logger: Logger) {
  async function signTokens(claims: TokenClaims): Promise<Tokens> {
    const [accessToken, refreshToken] = await Promise.all([
      tokenService.access.sign(claims),
      tokenService.refresh.sign(claims),
    ]);
    return { accessToken, accessTokenExpiresIn: ACCESS_TOKEN_SECONDS, refreshToken };
  }

  async function startSession(userId: string): Promise<Tokens> {
    const sessionId = randomUUID();
    const tokens = await signTokens({ userId, sessionId });
    await SessionModel.create({
      _id: sessionId,
      userId,
      refreshTokenHash: hashToken(tokens.refreshToken),
      expiresAt: refreshExpiry(),
    });
    return tokens;
  }

  return {
    async register({ password, ...profile }: Registration): Promise<AuthResponse> {
      const passwordHash = await hashPassword(password);
      const user = await UserModel.create({ ...profile, passwordHash }).catch((error: unknown) => {
        if (isDuplicateKey(error)) {
          throw conflict('EMAIL_TAKEN', 'An account with this email already exists');
        }
        throw error;
      });
      return { user: toUserDto(user), tokens: await startSession(user._id) };
    },

    async login({ email, password }: Credentials): Promise<AuthResponse> {
      const user = await UserModel.findOne({ email }).select('+passwordHash').lean();
      const valid = await verifyPassword(user?.passwordHash, password);
      if (!user || !valid) {
        throw unauthorized('INVALID_CREDENTIALS', 'Email or password is incorrect');
      }
      return { user: toUserDto(user), tokens: await startSession(user._id) };
    },

    async refresh(refreshToken: string): Promise<Tokens> {
      const claims = await tokenService.refresh.verify(refreshToken);
      if (!claims) throw invalidRefreshToken();

      const tokens = await signTokens(claims);
      // Matching on the old hash makes the swap atomic: of two parallel calls, one wins.
      const rotated = await SessionModel.updateOne(
        {
          _id: claims.sessionId,
          userId: claims.userId,
          refreshTokenHash: hashToken(refreshToken),
        },
        { refreshTokenHash: hashToken(tokens.refreshToken), expiresAt: refreshExpiry() },
      );
      if (rotated.matchedCount === 1) return tokens;

      const revoked = await SessionModel.deleteOne({ _id: claims.sessionId });
      if (revoked.deletedCount === 1) {
        logger.warn({ sessionId: claims.sessionId }, 'Refresh token reused, session revoked');
      }
      throw invalidRefreshToken();
    },

    /** Signs out every other device, because one of them may be why the password changes. */
    async changePassword(
      { userId, sessionId }: TokenClaims,
      { currentPassword, newPassword }: PasswordChange,
    ): Promise<void> {
      // Not a 401: the session is fine, and the app would try to refresh it.
      const wrongPassword = () =>
        new AppError(403, 'WRONG_PASSWORD', 'The current password is incorrect');
      const user = await UserModel.findById(userId).select('+passwordHash').lean();
      if (!user || !(await verifyPassword(user.passwordHash, currentPassword))) {
        throw wrongPassword();
      }
      const passwordHash = await hashPassword(newPassword);
      await mongoose.connection.transaction(async (session) => {
        // Fails when another device has changed the password in the meantime.
        const changed = await UserModel.updateOne(
          { _id: userId, passwordHash: user.passwordHash },
          { passwordHash },
          { session },
        );
        if (changed.matchedCount === 0) throw wrongPassword();
        await SessionModel.deleteMany({ userId, _id: { $ne: sessionId } }, { session });
      });
    },

    /** Idempotent: an unknown or expired token means there is nothing left to end. */
    async logout(refreshToken: string): Promise<void> {
      const claims = await tokenService.refresh.verify(refreshToken);
      if (claims) await SessionModel.deleteOne({ _id: claims.sessionId, userId: claims.userId });
    },

    /** Checking the session makes logout and revocation immediate, not 15 minutes late. */
    async authenticate(accessToken: string): Promise<TokenClaims | null> {
      const claims = await tokenService.access.verify(accessToken);
      if (!claims) return null;
      const session = await SessionModel.exists({ _id: claims.sessionId, userId: claims.userId });
      return session ? claims : null;
    },
  };
}

export type AuthService = ReturnType<typeof createAuthService>;
