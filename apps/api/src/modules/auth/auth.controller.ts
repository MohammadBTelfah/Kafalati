import type { RequestHandler } from 'express';
import {
  changePasswordBodySchema,
  loginBodySchema,
  refreshBodySchema,
  registerBodySchema,
} from './auth.schema.js';
import type { AuthService } from './auth.service.js';
import { authOf } from './require-auth.js';

export function createAuthController(service: AuthService) {
  const register: RequestHandler = async (req, res) => {
    res.status(201).json(await service.register(registerBodySchema.parse(req.body)));
  };
  const login: RequestHandler = async (req, res) => {
    res.json(await service.login(loginBodySchema.parse(req.body)));
  };
  const refresh: RequestHandler = async (req, res) => {
    res.json(await service.refresh(refreshBodySchema.parse(req.body).refreshToken));
  };
  const logout: RequestHandler = async (req, res) => {
    await service.logout(refreshBodySchema.parse(req.body).refreshToken);
    res.status(204).end();
  };
  const changePassword: RequestHandler = async (req, res) => {
    await service.changePassword(authOf(res), changePasswordBodySchema.parse(req.body));
    res.status(204).end();
  };
  return { register, login, refresh, logout, changePassword };
}
