import { z } from 'zod';

const NAME = /^[\p{L}\p{M}][\p{L}\p{M} .'’-]*$/u;
// The international form (E.164), so the same number is always stored the same way.
const PHONE = /^\+[1-9]\d{7,14}$/;

export const fullNameSchema = z
  .string()
  .transform((name) => name.normalize('NFC').trim().replace(/\s+/g, ' '))
  .pipe(z.string().min(2).max(80).regex(NAME))
  .meta({ type: 'string', minLength: 2, maxLength: 80, example: 'سارة أحمد' });

export const phoneSchema = z
  .string()
  .trim()
  .regex(PHONE)
  .meta({ description: 'E.164', example: '+962790000000' });

export const userSchema = z
  .object({
    id: z.uuid(),
    email: z.email(),
    fullName: z.string(),
    phone: z.string(),
    photoVersion: z
      .uuid()
      .nullable()
      .meta({ description: 'Changes with every new photo. Null when there is none.' }),
    createdAt: z.iso.datetime(),
  })
  .meta({ id: 'User' });

export const updateMeBodySchema = z
  .object({ fullName: fullNameSchema, phone: phoneSchema })
  .partial()
  .refine((changes) => Object.keys(changes).length > 0, 'Nothing to change')
  .meta({ id: 'UpdateMeRequest', minProperties: 1 });

export type ProfileChanges = z.infer<typeof updateMeBodySchema>;
export type UserDto = z.infer<typeof userSchema>;
