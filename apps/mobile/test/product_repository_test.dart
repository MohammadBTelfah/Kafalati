import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/database/app_database.dart';
import 'package:kafalati/features/products/data/product_repository.dart';

import 'fake_api.dart';
import 'products.dart';

void main() {
  final now = DateTime(2026, 12, 26, 9);
  late AppDatabase db;
  late ProductRepository mine;
  late ProductRepository other;
  setUp(() {
    db = memoryDatabase();
    mine = ProductRepository(db, 'me', () => now);
    other = ProductRepository(db, 'other', () => now);
  });
  tearDown(() => db.close());

  test('saves every field and replaces on edit', () async {
    final product = endingIn(
      50,
      now,
      store: 'متجر',
      serialNumber: 'SN-1',
    ).copyWith(price: 12500, notes: 'ملاحظة');
    await mine.save(product);
    expect(await mine.watchAll().first, [product]);

    final edited = product.copyWith(name: 'غسالة', price: null);
    await mine.save(edited);
    expect(await mine.watchAll().first, [edited]);
  });

  test('sorts by the nearest end', () async {
    for (final days in [200, -5, 20]) {
      await mine.save(endingIn(days, now, name: '$days'));
    }
    final names = (await mine.watchAll().first).map((p) => p.name);
    expect(names, ['-5', '20', '200']);
  });

  test('deletes, restores, and never touches another user', () async {
    final product = endingIn(50, now);
    await mine.save(product);
    await other.save(endingIn(60, now));

    await other.delete(product.id);
    expect(await mine.watchAll().first, hasLength(1));

    await mine.delete(product.id);
    expect(await mine.watchAll().first, isEmpty);
    await mine.restore(product.id);
    expect(await mine.watchAll().first, [product]);

    await mine.clear();
    expect(await mine.watchAll().first, isEmpty);
    expect(await other.watchAll().first, hasLength(1));
  });
}
