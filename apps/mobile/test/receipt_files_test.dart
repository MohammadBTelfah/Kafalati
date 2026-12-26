import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/database/app_database.dart';
import 'package:kafalati/core/media/photo_picker.dart';
import 'package:kafalati/core/storage/receipt_files.dart';
import 'package:kafalati/features/products/data/outbox.dart';

import 'fake_api.dart';

void main() {
  test('saves, reads and cleans up images', () async {
    final root = await Directory.systemTemp.createTemp('kafalati');
    addTearDown(() => root.delete(recursive: true));
    final files = ReceiptFiles(() async => root);
    final kept = await files.save(photoBytes);
    final old = await files.save(photoBytes);
    await files.deleteExcept({kept});
    expect(await files.read(kept), photoBytes);
    expect(await files.read(old), isNull);
    // A name can never lead out of the folder.
    await File('${root.path}/secret').writeAsString('x');
    expect(await files.read('../secret'), isNull);
  });

  test('deletes the copies that the camera leaves', () async {
    final root = await Directory.systemTemp.createTemp('kafalati');
    addTearDown(() => root.delete(recursive: true));
    final copy = File('${root.path}/a/1.JPG');
    final other = File('${root.path}/etilqs_1');
    await copy.create(recursive: true);
    await other.create();
    await deleteImagesIn(root);
    expect(copy.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  test('spares new files while sync may still need them', () async {
    final root = await Directory.systemTemp.createTemp('kafalati');
    addTearDown(() => root.delete(recursive: true));
    final files = ReceiptFiles(() async => root);
    final name = await files.save(photoBytes);
    await files.deleteExcept({}, olderThan: const Duration(minutes: 5));
    expect(await files.read(name), isNotNull);
  });

  test('keeps the products of the first version of the database', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(
            'CREATE TABLE products (id TEXT NOT NULL PRIMARY KEY, user_id TEXT NOT NULL, '
            'name TEXT NOT NULL, category TEXT NOT NULL, store TEXT, price INTEGER, '
            'currency TEXT NOT NULL, purchase_date TEXT NOT NULL, '
            'warranty_months INTEGER NOT NULL, serial_number TEXT, notes TEXT, '
            'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, deleted_at INTEGER)',
          )
          ..execute(
            "INSERT INTO products VALUES ('1', 'me', 'ثلاجة', 'kitchen', NULL, NULL, 'JOD', "
            "'2026-01-31', 12, NULL, NULL, 0, 0, NULL)",
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    addTearDown(db.close);
    final row = await db.select(db.products).getSingle();
    expect(row.name, 'ثلاجة');
    expect(row.receiptImage, isNull);
    expect(await db.receiptImages(), isEmpty);
    // It was only on this phone, so sync has to send it.
    final waiting = await db.select(db.outbox).getSingle();
    expect((waiting.productId, waiting.type), ('1', OperationType.create));
  });
}
