import {
  OpenAPIRegistry,
  OpenApiGeneratorV31,
  type ResponseConfig,
} from '@asteasolutions/zod-to-openapi';
import { z } from 'zod';
import { errorResponseSchema } from '../http/error.schema.js';
import {
  authResponseSchema,
  changePasswordBodySchema,
  loginBodySchema,
  refreshBodySchema,
  registerBodySchema,
  tokensSchema,
} from '../modules/auth/auth.schema.js';
import {
  createProductBodySchema,
  listProductsQuerySchema,
  productPageSchema,
  productParamsSchema,
  productSchema,
  updateProductBodySchema,
} from '../modules/products/products.schema.js';
import {
  receiptBodySchema,
  scanResultSchema,
  signedLinkSchema,
  signedUploadSchema,
} from '../modules/receipts/receipts.schema.js';
import {
  pullQuerySchema,
  pullResponseSchema,
  pushBodySchema,
  pushResponseSchema,
} from '../modules/sync/sync.schema.js';
import { PHOTO_TYPES } from '../modules/users/photo.js';
import { updateMeBodySchema, userSchema } from '../modules/users/users.schema.js';

const json = (description: string, schema: z.ZodType): ResponseConfig => ({
  description,
  content: { 'application/json': { schema } },
});
const body = (schema: z.ZodType) => ({
  body: { required: true, content: { 'application/json': { schema } } },
});

const binary = z.string().meta({ format: 'binary' });

const ERRORS = {
  400: 'Invalid request',
  401: 'Not authenticated',
  403: 'Not allowed',
  404: 'Not found',
  409: 'Conflict',
  413: 'File is too large',
  415: 'File type is not supported',
  429: 'Too many requests',
  503: 'Service unavailable',
} as const;
const errors = (...statuses: (keyof typeof ERRORS)[]) =>
  Object.fromEntries(statuses.map((s) => [s, json(ERRORS[s], errorResponseSchema)]));

export function buildOpenApiDocument() {
  const registry = new OpenAPIRegistry();
  const bearer = registry.registerComponent('securitySchemes', 'bearerAuth', {
    type: 'http',
    scheme: 'bearer',
    bearerFormat: 'JWT',
  });
  const security = [{ [bearer.name]: [] }];

  registry.registerPath({
    method: 'get',
    path: '/health',
    operationId: 'health',
    tags: ['health'],
    responses: {
      200: json('API and database are up', z.object({ status: z.literal('ok') })),
      ...errors(503),
    },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/auth/register',
    operationId: 'register',
    tags: ['auth'],
    request: body(registerBodySchema),
    responses: { 201: json('Account created', authResponseSchema), ...errors(400, 409, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/auth/login',
    operationId: 'login',
    tags: ['auth'],
    request: body(loginBodySchema),
    responses: { 200: json('Signed in', authResponseSchema), ...errors(400, 401, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/auth/refresh',
    operationId: 'refresh',
    tags: ['auth'],
    description: 'Rotates the refresh token. Sending an already used token revokes the session.',
    request: body(refreshBodySchema),
    responses: { 200: json('New tokens', tokensSchema), ...errors(400, 401, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/auth/logout',
    operationId: 'logout',
    tags: ['auth'],
    request: body(refreshBodySchema),
    responses: { 204: { description: 'Session ended' }, ...errors(400, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/auth/password',
    operationId: 'changePassword',
    tags: ['auth'],
    description: 'Changes the password and ends every other session of the user.',
    security,
    request: body(changePasswordBodySchema),
    responses: { 204: { description: 'Password changed' }, ...errors(400, 401, 403, 429) },
  });
  registry.registerPath({
    method: 'patch',
    path: '/v1/me',
    operationId: 'updateMe',
    tags: ['users'],
    security,
    request: body(updateMeBodySchema),
    responses: { 200: json('Updated user', userSchema), ...errors(400, 401, 429) },
  });
  registry.registerPath({
    method: 'get',
    path: '/v1/me',
    operationId: 'getMe',
    tags: ['users'],
    security,
    responses: { 200: json('Signed-in user', userSchema), ...errors(401, 429) },
  });
  registry.registerPath({
    method: 'delete',
    path: '/v1/me',
    operationId: 'deleteMe',
    tags: ['users'],
    description:
      'Permanently deletes the account with its photo, products, receipt images and sessions.',
    security,
    responses: { 204: { description: 'Account deleted' }, ...errors(401, 429, 503) },
  });
  registry.registerPath({
    method: 'get',
    path: '/v1/me/photo',
    operationId: 'getMyPhoto',
    tags: ['users'],
    security,
    responses: {
      200: { description: 'Profile photo', content: { 'image/jpeg': { schema: binary } } },
      ...errors(401, 404, 429),
    },
  });
  registry.registerPath({
    method: 'put',
    path: '/v1/me/photo',
    operationId: 'putMyPhoto',
    tags: ['users'],
    description: 'Up to 2 MB. Saved as a 512 px square JPEG without the original metadata.',
    security,
    request: {
      body: {
        required: true,
        content: Object.fromEntries(PHOTO_TYPES.map((type) => [type, { schema: binary }])),
      },
    },
    responses: { 200: json('Saved', userSchema), ...errors(400, 401, 413, 415, 429) },
  });
  registry.registerPath({
    method: 'delete',
    path: '/v1/me/photo',
    operationId: 'deleteMyPhoto',
    tags: ['users'],
    security,
    responses: { 204: { description: 'Photo removed' }, ...errors(401, 429) },
  });
  registry.registerPath({
    method: 'get',
    path: '/v1/products',
    operationId: 'listProducts',
    tags: ['products'],
    description: 'Sorted by nearest warranty end. Search covers name, store and serial number.',
    security,
    request: { query: listProductsQuerySchema },
    responses: { 200: json('One page', productPageSchema), ...errors(400, 401, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/products',
    operationId: 'createProduct',
    tags: ['products'],
    security,
    request: body(createProductBodySchema),
    responses: { 201: json('Created', productSchema), ...errors(400, 401, 409, 429) },
  });
  registry.registerPath({
    method: 'get',
    path: '/v1/products/{id}',
    operationId: 'getProduct',
    tags: ['products'],
    security,
    request: { params: productParamsSchema },
    responses: { 200: json('Product', productSchema), ...errors(400, 401, 404, 429) },
  });
  registry.registerPath({
    method: 'patch',
    path: '/v1/products/{id}',
    operationId: 'updateProduct',
    tags: ['products'],
    description: 'Changes only the fields that are sent.',
    security,
    request: { params: productParamsSchema, ...body(updateProductBodySchema) },
    responses: { 200: json('Updated', productSchema), ...errors(400, 401, 404, 429) },
  });
  registry.registerPath({
    method: 'delete',
    path: '/v1/products/{id}',
    operationId: 'deleteProduct',
    tags: ['products'],
    security,
    request: { params: productParamsSchema },
    responses: { 204: { description: 'Deleted' }, ...errors(400, 401, 404, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/uploads/sign',
    operationId: 'signUpload',
    tags: ['receipts'],
    description: 'A form for uploading one private receipt image. It works for 10 minutes.',
    security,
    responses: { 201: json('Signed form', signedUploadSchema), ...errors(401, 429, 503) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/receipts/scan',
    operationId: 'scanReceipt',
    tags: ['receipts'],
    description:
      'Reads an uploaded image once and deletes it. Nothing is saved: the user reviews the result.',
    security,
    request: body(receiptBodySchema),
    responses: {
      200: json('What was found', scanResultSchema),
      ...errors(400, 401, 404, 429, 503),
    },
  });

  registry.registerPath({
    method: 'post',
    path: '/v1/receipts/link',
    operationId: 'linkReceipt',
    tags: ['receipts'],
    description: 'A private link for downloading one image. It works for 5 minutes.',
    security,
    request: body(receiptBodySchema),
    responses: { 200: json('Link', signedLinkSchema), ...errors(400, 401, 404, 429, 503) },
  });
  registry.registerPath({
    method: 'get',
    path: '/v1/sync',
    operationId: 'pullChanges',
    tags: ['sync'],
    description: 'Products that changed after the cursor, including deleted ones.',
    security,
    request: { query: pullQuerySchema },
    responses: { 200: json('Changes', pullResponseSchema), ...errors(400, 401, 429) },
  });
  registry.registerPath({
    method: 'post',
    path: '/v1/sync',
    operationId: 'pushChanges',
    tags: ['sync'],
    description: 'Runs changes from a device in order. Sending an operation again does nothing.',
    security,
    request: body(pushBodySchema),
    responses: { 200: json('One result each', pushResponseSchema), ...errors(400, 401, 413, 429) },
  });

  return new OpenApiGeneratorV31(registry.definitions).generateDocument({
    openapi: '3.1.0',
    info: { title: 'Kafalati API', version: '1.0.0' },
  });
}
