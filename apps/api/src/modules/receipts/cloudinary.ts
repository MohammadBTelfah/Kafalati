import { createHash } from 'node:crypto';
import { AppError } from '../../http/errors.js';

export interface CloudinaryCredentials {
  cloudName: string;
  apiKey: string;
  apiSecret: string;
}

const TIMEOUT_MS = 20_000;

const unavailable = () =>
  new AppError(503, 'STORAGE_UNAVAILABLE', 'The image service is not available, try again later');

/** The few Cloudinary calls the app needs. The secret stays in here and is never sent. */
export function createCloudinary({ cloudName, apiKey, apiSecret }: CloudinaryCredentials) {
  const base = `https://api.cloudinary.com/v1_1/${encodeURIComponent(cloudName)}`;

  /** Adds the signature, so nobody can change a parameter without the server. */
  function sign(params: Record<string, string>): Record<string, string> {
    const text = Object.entries(params)
      .sort(([a], [b]) => (a < b ? -1 : 1))
      .map(([key, value]) => `${key}=${value}`)
      .join('&');
    const signature = createHash('sha256')
      .update(text + apiSecret)
      .digest('hex');
    return { ...params, api_key: apiKey, signature };
  }

  async function call(url: string, init: RequestInit): Promise<{ status: number; body: unknown }> {
    let response: Response;
    let body: unknown;
    try {
      response = await fetch(url, { ...init, signal: AbortSignal.timeout(TIMEOUT_MS) });
      body = await response.json();
    } catch {
      throw unavailable();
    }
    if (!response.ok && response.status !== 404) throw unavailable();
    return { status: response.status, body };
  }

  return {
    uploadUrl: `${base}/image/upload`,
    downloadUrl: `${base}/image/download`,
    sign,

    /** Runs an action on a stored image. Returns null when the image does not exist. */
    async post(action: 'explicit' | 'destroy', params: Record<string, string>): Promise<unknown> {
      const { status, body } = await call(`${base}/image/${action}`, {
        method: 'POST',
        body: new URLSearchParams(sign(params)),
      });
      return status === 404 ? null : body;
    },

    /** Deletes up to 1000 images. Returns true when there are more. */
    async deleteByPrefix(prefix: string): Promise<boolean> {
      const query = new URLSearchParams({ prefix, invalidate: 'true' });
      const { body } = await call(`${base}/resources/image/authenticated?${query.toString()}`, {
        method: 'DELETE',
        headers: {
          Authorization: `Basic ${Buffer.from(`${apiKey}:${apiSecret}`).toString('base64')}`,
        },
      });
      return typeof body === 'object' && body !== null && 'partial' in body && !!body.partial;
    },
  };
}

export type Cloudinary = ReturnType<typeof createCloudinary>;
