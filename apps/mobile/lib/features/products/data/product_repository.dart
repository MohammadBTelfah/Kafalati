import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/product.dart';
import 'outbox.dart';
import 'product_fields.dart';

/// One user's products on this phone. Every change also goes into the outbox, in the same
/// transaction, so it reaches the server even when the app closes right after.
class ProductRepository {
  ProductRepository(this._db, this._userId, this._now);

  final AppDatabase _db;
  final String _userId;
  final DateTime Function() _now;

  /// The nearest warranty end comes first.
  Stream<List<Product>> watchAll() {
    final query = _db.select(_db.products)
      ..where((p) => p.userId.equals(_userId) & p.deletedAt.isNull());
    return query.watch().map(
      (rows) => rows.map(toProduct).toList()
        ..sort((a, b) {
          final byEnd = a.warrantyEnd.compareTo(b.warrantyEnd);
          return byEnd != 0 ? byEnd : a.id.compareTo(b.id);
        }),
    );
  }

  /// Adds the product, or changes the one with the same id.
  ///
  /// [original] is what the user saw before editing. Only fields that differ from it are
  /// changed, so a change that arrived from another device meanwhile is not undone.
  Future<void> save(Product product, {Product? original}) =>
      _db.transaction(() async {
        final row = await _db.productRow(_userId, product.id);
        if (row == null) {
          await _insert(product);
          return;
        }
        final before = original ?? toProduct(row);
        final old = fieldsOfProduct(before);
        final edited = fieldsOfProduct(product);
        final changes = <String, FieldChange>{
          for (final MapEntry(:key, :value) in edited.entries)
            if (value != old[key]) key: (base: old[key], value: value),
        };

        final newImage = product.receiptImage;
        final imageChanged = newImage != before.receiptImage;
        final imageRemoved = imageChanged && newImage == null;
        if (imageRemoved && row.receiptImageKey != null) {
          changes[imageKeyField] = (base: row.receiptImageKey, value: null);
        }
        if (changes.isEmpty && !imageChanged) return;

        final merged = {
          ...fieldsOfRow(row),
          for (final change in changes.entries) change.key: change.value.value,
        };
        await _db.updateProduct(
          _userId,
          product.id,
          companionOf(merged).copyWith(
            updatedAt: Value(_now()),
            // A new image keeps the old key until it is uploaded. Then the key changes too.
            receiptImage: imageChanged ? Value(newImage) : const Value.absent(),
            imagePending: imageChanged
                ? Value(!imageRemoved)
                : const Value.absent(),
            receiptImageKey: imageRemoved
                ? const Value(null)
                : const Value.absent(),
          ),
        );
        await _db.enqueueChanges(_userId, product.id, changes);
      });

  Future<void> _insert(Product product) async {
    final fields = {...fieldsOfProduct(product), imageKeyField: null};
    await _db
        .into(_db.products)
        .insert(
          companionOf(fields).copyWith(
            id: Value(product.id),
            userId: Value(_userId),
            receiptImage: Value(product.receiptImage),
            imagePending: Value(product.receiptImage != null),
            createdAt: Value(product.createdAt),
            updatedAt: Value(_now()),
          ),
        );
    await _db.enqueue(_userId, product.id, OperationType.create, fields);
  }

  Future<void> delete(String id) =>
      _setDeleted(id, _now(), OperationType.delete);

  Future<void> restore(String id) =>
      _setDeleted(id, null, OperationType.restore);

  Future<void> _setDeleted(
    String id,
    DateTime? deletedAt,
    OperationType operation,
  ) => _db.transaction(() async {
    final changed = await _db.updateProduct(
      _userId,
      id,
      ProductsCompanion(deletedAt: Value(deletedAt), updatedAt: Value(_now())),
    );
    if (changed > 0) await _db.enqueue(_userId, id, operation);
  });

  /// Removes this user's records from the phone completely.
  Future<void> clear() => _db.clearUser(_userId);
}
