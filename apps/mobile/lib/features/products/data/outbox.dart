import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import 'product_fields.dart';

/// [base] is the value before the change. It lets the server see whether another device
/// changed the same field first.
typedef FieldChange = ({Object? base, Object? value});

/// Named like the API's operations.
enum OperationType { create, update, delete, restore }

/// Writing to the outbox. Call these inside the transaction that changes the product.
extension OutboxWriter on AppDatabase {
  Future<ProductRow?> productRow(String userId, String id) => (select(
    products,
  )..where((p) => p.userId.equals(userId) & p.id.equals(id))).getSingleOrNull();

  Future<int> updateProduct(
    String userId,
    String id,
    ProductsCompanion changes,
  ) => (update(
    products,
  )..where((p) => p.userId.equals(userId) & p.id.equals(id))).write(changes);

  Future<void> enqueue(
    String userId,
    String productId,
    OperationType type, [
    Fields payload = const {},
  ]) => into(outbox).insert(
    OutboxCompanion.insert(
      opId: const Uuid().v4(),
      userId: userId,
      productId: productId,
      type: type,
      payload: jsonEncode(payload),
    ),
  );

  /// Call after the row has the new values.
  Future<void> enqueueChanges(
    String userId,
    String productId,
    Map<String, FieldChange> changes,
  ) async {
    if (changes.isEmpty) return;
    final row = (await productRow(userId, productId))!;
    final fields = fieldsOfRow(row);
    if (!row.onServer && !await _isCreating(productId)) {
      // The server refused the product before. The corrected one is sent as new.
      await enqueue(userId, productId, OperationType.create, fields);
      return;
    }
    // A price means nothing without its currency, so the server gets both.
    final pair = {
      if (changes.containsKey('price') || changes.containsKey('currency'))
        for (final key in ['price', 'currency'])
          key: changes[key] ?? (base: fields[key], value: fields[key]),
    };
    await enqueue(userId, productId, OperationType.update, {
      for (final MapEntry(:key, :value) in {...changes, ...pair}.entries)
        key: {'base': value.base, 'value': value.value},
    });
  }

  Future<bool> _isCreating(String productId) async {
    final query = select(outbox)
      ..where(
        (o) =>
            o.productId.equals(productId) &
            o.type.equalsValue(OperationType.create),
      );
    return (await query.get()).isNotEmpty;
  }

  Future<void> clearUser(String userId) => transaction(() async {
    await (delete(products)..where((t) => t.userId.equals(userId))).go();
    await (delete(outbox)..where((t) => t.userId.equals(userId))).go();
    await (delete(syncIssues)..where((t) => t.userId.equals(userId))).go();
    await (delete(syncCursors)..where((t) => t.userId.equals(userId))).go();
  });
}
