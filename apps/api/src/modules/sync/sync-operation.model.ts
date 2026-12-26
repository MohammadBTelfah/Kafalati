import { Schema, model } from 'mongoose';
import type { Conflict, SyncResult } from './sync.schema.js';

export interface SyncOperationRecord {
  /** `<user>:<operation>` */
  _id: string;
  userId: string;
  status: SyncResult['status'];
  code: string | null;
  conflicts: Conflict[];
  createdAt: Date;
}

const DAYS_KEPT = 30;

/** Remembers what was done, so an operation that is sent twice runs once. */
const operationSchema = new Schema<SyncOperationRecord>(
  {
    _id: { type: String, required: true },
    userId: { type: String, required: true, index: true },
    status: { type: String, required: true },
    code: { type: String, default: null },
    conflicts: { type: [Schema.Types.Mixed], default: [] } as never,
    createdAt: { type: Date, default: Date.now, expires: DAYS_KEPT * 24 * 60 * 60 },
  },
  { versionKey: false },
);

export const SyncOperationModel = model('SyncOperation', operationSchema);
