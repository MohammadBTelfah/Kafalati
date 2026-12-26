import { z } from 'zod';
import { fullNameSchema, phoneSchema, userSchema } from '../users/users.schema.js';

const email = z
  .string()
  .trim()
  .toLowerCase()
  .max(254)
  .check(z.email())
  .meta({ format: 'email', example: 'sara@example.com' });

const password = z.string().min(10).max(128);

export const registerBodySchema = z
  .object({
    fullName: fullNameSchema,
    phone: phoneSchema,
    email,
    password,
  })
  .meta({ id: 'RegisterRequest' });

// Login does not repeat the password rules, so changing them never locks anyone out.
export const loginBodySchema = z
  .object({ email, password: z.string().min(1).max(128) })
  .meta({ id: 'LoginRequest' });

export const changePasswordBodySchema = z
  .object({ currentPassword: z.string().min(1).max(128), newPassword: password })
  .refine((body) => body.newPassword !== body.currentPassword, {
    path: ['newPassword'],
    message: 'The new password must be different',
  })
  .meta({ id: 'ChangePasswordRequest' });

export const refreshBodySchema = z
  .object({ refreshToken: z.string().min(1).max(2048) })
  .meta({ id: 'RefreshRequest' });

export const tokensSchema = z
  .object({
    accessToken: z.string(),
    accessTokenExpiresIn: z.int().meta({ description: 'Seconds', example: 900 }),
    refreshToken: z.string(),
  })
  .meta({ id: 'Tokens' });

export const authResponseSchema = z
  .object({ user: userSchema, tokens: tokensSchema })
  .meta({ id: 'AuthResponse' });

export type Registration = z.infer<typeof registerBodySchema>;
export type Credentials = z.infer<typeof loginBodySchema>;
export type PasswordChange = z.infer<typeof changePasswordBodySchema>;
export type Tokens = z.infer<typeof tokensSchema>;
export type AuthResponse = z.infer<typeof authResponseSchema>;
