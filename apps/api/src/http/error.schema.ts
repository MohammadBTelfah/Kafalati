import { z } from 'zod';

export const errorResponseSchema = z
  .object({
    error: z.object({
      code: z.string().meta({ example: 'VALIDATION_ERROR' }),
      message: z.string(),
      details: z
        .array(z.object({ path: z.string(), message: z.string() }))
        .nullable()
        .meta({ description: 'Field-level problems for VALIDATION_ERROR, otherwise null' }),
    }),
  })
  .meta({ id: 'ErrorResponse' });
