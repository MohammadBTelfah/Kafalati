import type { RequestHandler } from 'express';
import { authOf } from '../auth/require-auth.js';
import {
  createProductBodySchema,
  listProductsQuerySchema,
  productParamsSchema,
  updateProductBodySchema,
} from './products.schema.js';
import * as service from './products.service.js';

export const list: RequestHandler = async (req, res) => {
  res.json(
    await service.listProducts(authOf(res).userId, listProductsQuerySchema.parse(req.query)),
  );
};

export const create: RequestHandler = async (req, res) => {
  const body = createProductBodySchema.parse(req.body);
  res.status(201).json(await service.createProduct(authOf(res).userId, body));
};

export const get: RequestHandler = async (req, res) => {
  const { id } = productParamsSchema.parse(req.params);
  res.json(await service.getProduct(authOf(res).userId, id));
};

export const update: RequestHandler = async (req, res) => {
  const { id } = productParamsSchema.parse(req.params);
  const body = updateProductBodySchema.parse(req.body);
  res.json(await service.updateProduct(authOf(res).userId, id, body));
};

export const remove: RequestHandler = async (req, res) => {
  const { id } = productParamsSchema.parse(req.params);
  await service.deleteProduct(authOf(res).userId, id);
  res.status(204).end();
};
