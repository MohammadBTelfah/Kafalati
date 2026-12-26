import { AppError } from '../src/http/errors.js';
import type { ReceiptStorage } from '../src/modules/receipts/receipt-storage.js';

export class FakeStorage implements ReceiptStorage {
  removed: string[] = [];
  down = false;

  signUpload(key: string) {
    return {
      url: 'https://images.example/upload',
      fields: { public_id: key },
      expiresAt: new Date(Date.now() + 600_000),
    };
  }
  signRead(key: string) {
    return { url: `https://images.example/${key}`, expiresAt: new Date(Date.now() + 300_000) };
  }
  remove(key: string) {
    this.removed.push(key);
    return Promise.resolve();
  }
  removeAllOf(userId: string) {
    if (this.down) return Promise.reject(new AppError(503, 'STORAGE_UNAVAILABLE', 'down'));
    return this.remove(userId);
  }
}
