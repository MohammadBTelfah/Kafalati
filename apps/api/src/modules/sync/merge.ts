import type { ProductRecord } from '../products/product.model.js';
import type { Changes, Conflict } from './sync.schema.js';

type Field = keyof Changes;
type Value = string | number | null;

/** A price means nothing without its currency, so the two are merged as one. */
const PRICE: Field[] = ['price', 'currency'];

/**
 * Decides which changes to take. A field that nobody else changed takes the new value. When
 * another device changed the same field first, the saved value stays.
 */
export function mergeChanges(saved: Pick<ProductRecord, Field>, changes: Changes) {
  const accepted: Partial<Record<Field, Value>> = {};
  const conflicts: Conflict[] = [];
  const sent = Object.keys(changes) as Field[];
  const groups = [
    ...sent.filter((field) => !PRICE.includes(field)).map((field) => [field]),
    PRICE.filter((field) => sent.includes(field)),
  ];

  for (const group of groups) {
    const parts = group.flatMap((field) => {
      const change = changes[field];
      return change ? [{ field, ...change, now: saved[field] ?? null }] : [];
    });
    const different = parts.filter(({ now, value }) => now !== value);
    if (parts.every(({ now, base }) => now === base)) {
      for (const { field, value } of different) accepted[field] = value;
    } else {
      // Nothing is lost when both devices made the same change.
      for (const { field, value, now } of different) {
        conflicts.push({ field, yours: value, saved: now });
      }
    }
  }
  return { accepted, conflicts };
}
