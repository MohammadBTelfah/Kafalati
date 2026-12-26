import { mergeChanges } from '../../src/modules/sync/merge.js';
import type { Changes } from '../../src/modules/sync/sync.schema.js';

const saved = {
  name: 'Fridge',
  category: 'kitchen',
  store: null,
  price: 12500,
  currency: 'JOD',
  purchaseDate: '2026-01-31',
  warrantyMonths: 12,
  serialNumber: null,
  notes: null,
  receiptImageKey: null,
} as const;
const merge = (changes: Changes) => mergeChanges(saved, changes);

describe('mergeChanges', () => {
  it('takes fields that nobody else changed and keeps the rest', () => {
    expect(
      merge({
        store: { base: null, value: 'Smart Buy' },
        name: { base: 'Old name', value: 'My name' },
      }),
    ).toEqual({
      accepted: { store: 'Smart Buy' },
      conflicts: [{ field: 'name', yours: 'My name', saved: 'Fridge' }],
    });
  });

  it('sees no conflict when both devices made the same change', () => {
    expect(merge({ name: { base: 'Old name', value: 'Fridge' } })).toEqual({
      accepted: {},
      conflicts: [],
    });
  });

  it('never joins a price with a currency from another device', () => {
    // This device saw 12500 as USD, but another one has changed the currency to JOD.
    expect(
      merge({ price: { base: 12500, value: 9900 }, currency: { base: 'USD', value: 'USD' } }),
    ).toEqual({
      accepted: {},
      conflicts: [
        { field: 'price', yours: 9900, saved: 12500 },
        { field: 'currency', yours: 'USD', saved: 'JOD' },
      ],
    });
    expect(
      merge({ price: { base: 12500, value: 9900 }, currency: { base: 'JOD', value: 'USD' } })
        .accepted,
    ).toEqual({ price: 9900, currency: 'USD' });
  });
});
