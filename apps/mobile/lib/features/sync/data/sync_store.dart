import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/today.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../products/data/outbox.dart';
import '../../products/data/product_fields.dart';
import '../domain/product_issue.dart';
import 'sync_api.dart';

/// What one user's sync reads and writes on this phone.
class SyncStore {
  SyncStore(this._db, this._userId, this._now);

  final AppDatabase _db;
  final String _userId;
  final DateTime Function() _now;

  /// The field name of an issue about a change that was refused as a whole.
  static const _rejected = 'rejected';

  /// The API takes this many operations at once.
  static const _batch = 20;

  /// Changes and images that are only on this phone.
  Stream<int> watchPending() => _db
      .customSelect(
        'SELECT (SELECT COUNT(*) FROM outbox WHERE user_id = ?1) + '
        '(SELECT COUNT(*) FROM products WHERE user_id = ?1 AND image_pending '
        'AND deleted_at IS NULL) AS pending',
        variables: [Variable.withString(_userId)],
        readsFrom: {_db.outbox, _db.products},
      )
      .watchSingle()
      .map((row) => row.read<int>('pending'))
      .distinct();

  Future<List<Json>> nextOperations() async {
    final query = _db.select(_db.outbox)
      ..where((o) => o.userId.equals(_userId))
      ..orderBy([(o) => OrderingTerm.asc(o.position)])
      ..limit(_batch);
    return [
      for (final row in await query.get())
        {
          'opId': row.opId,
          'type': row.type.name,
          'productId': row.productId,
          ...switch (row.type) {
            OperationType.create => {'fields': jsonDecode(row.payload)},
            OperationType.update => {'changes': jsonDecode(row.payload)},
            _ => const {},
          },
        },
    ];
  }

  /// Removes the answered operations and takes over what the server decided.
  Future<void> applyResults(List<Json> operations, List<Json> results) =>
      _db.transaction(() async {
        final productIds = {
          for (final operation in operations)
            operation['opId']: operation['productId'] as String,
        };
        for (final result in results) {
          final productId = productIds[result['opId']];
          if (productId == null) continue;
          await (_db.delete(
            _db.outbox,
          )..where((o) => o.opId.equals(result['opId'] as String))).go();

          final server = result['product'] as Json?;
          if (result['status'] == 'rejected') {
            await _addIssue(productId, _rejected, null);
            // Without a copy on the server, the next edit sends the whole product again.
            if (server == null) await _markMissing(productId);
            continue;
          }
          for (final conflict in (result['conflicts'] as List).cast<Json>()) {
            if (conflict['yours'] == conflict['saved']) continue;
            await _addIssue(
              productId,
              conflict['field'] as String,
              conflict['yours'],
            );
          }
          if (server != null) await _apply(server);
        }
      });

  /// Null before the first complete pull.
  Future<int?> cursor() async {
    final query = _db.select(_db.syncCursors)
      ..where((c) => c.userId.equals(_userId));
    return (await query.getSingleOrNull())?.cursor;
  }

  Future<void> applyChanges(List<Json> changes, int cursor) =>
      _db.transaction(() async {
        for (final change in changes) {
          await _apply(change);
        }
        await _db
            .into(_db.syncCursors)
            .insertOnConflictUpdate(
              SyncCursorsCompanion.insert(userId: _userId, cursor: cursor),
            );
      });

  /// Takes the server's product, and puts changes that were not sent yet back on top.
  Future<void> _apply(Json server) async {
    final id = server['id'] as String;
    final row = await _db.productRow(_userId, id);
    var fields = <String, Object?>{...server};
    final deleted = server['deletedAt'] as String?;
    var deletedAt = deleted == null ? null : DateTime.parse(deleted);

    final waiting =
        await (_db.select(_db.outbox)
              ..where((o) => o.userId.equals(_userId) & o.productId.equals(id))
              ..orderBy([(o) => OrderingTerm.asc(o.position)]))
            .get();
    for (final operation in waiting) {
      final payload = jsonDecode(operation.payload) as Json;
      switch (operation.type) {
        case OperationType.create:
          fields = {...fields, ...payload};
        case OperationType.update:
          fields = {
            ...fields,
            for (final change in payload.entries)
              change.key: (change.value as Json)['value'],
          };
        case OperationType.delete:
          deletedAt = row?.deletedAt ?? _now();
        case OperationType.restore:
          deletedAt = null;
      }
    }

    final key = fields[imageKeyField] as String?;
    // An image that still has to be uploaded keeps its place and the key it replaces.
    final keepImage =
        row != null && (row.imagePending || row.receiptImageKey == key);
    final companion = companionOf(fields).copyWith(
      id: Value(id),
      userId: Value(_userId),
      receiptImageKey: keepImage ? const Value.absent() : Value(key),
      receiptImage: keepImage ? const Value.absent() : const Value(null),
      onServer: const Value(true),
      createdAt: Value(DateTime.parse(server['createdAt'] as String)),
      updatedAt: Value(DateTime.parse(server['updatedAt'] as String)),
      deletedAt: Value(deletedAt),
    );
    if (row == null) {
      await _db.into(_db.products).insert(companion);
    } else {
      await _db.updateProduct(_userId, id, companion);
    }
  }

  Future<void> _markMissing(String productId) => _db.updateProduct(
    _userId,
    productId,
    const ProductsCompanion(onServer: Value(false)),
  );

  // Images

  Future<ProductRow?> nextUpload() => _firstWhere(
    (p) => p.imagePending & p.onServer & p.receiptImage.isNotNull(),
  );

  /// Does nothing when the user has chosen another image during the upload.
  Future<void> setUploaded(ProductRow uploaded, String key) =>
      _db.transaction(() async {
        final row = await _db.productRow(_userId, uploaded.id);
        if (row == null || row.receiptImage != uploaded.receiptImage) return;
        await _db.updateProduct(
          _userId,
          row.id,
          ProductsCompanion(
            receiptImageKey: Value(key),
            imagePending: const Value(false),
          ),
        );
        await _db.enqueueChanges(_userId, row.id, {
          imageKeyField: (base: row.receiptImageKey, value: key),
        });
      });

  /// The image stays on this phone only.
  Future<void> giveUpUpload(ProductRow row) => _db.updateProduct(
    _userId,
    row.id,
    const ProductsCompanion(imagePending: Value(false)),
  );

  Future<List<ProductRow>> missingImages() =>
      (_db.select(_db.products)..where(
            (p) =>
                p.userId.equals(_userId) &
                p.deletedAt.isNull() &
                p.receiptImage.isNull() &
                p.receiptImageKey.isNotNull(),
          ))
          .get();

  /// Does nothing when the product has another image by now.
  Future<void> setDownloaded(ProductRow row, String file) =>
      (_db.update(_db.products)..where(
            (p) =>
                p.userId.equals(_userId) &
                p.id.equals(row.id) &
                p.receiptImage.isNull() &
                p.receiptImageKey.equals(row.receiptImageKey!),
          ))
          .write(ProductsCompanion(receiptImage: Value(file)));

  Future<ProductRow?> _firstWhere(
    Expression<bool> Function($ProductsTable p) filter,
  ) =>
      (_db.select(_db.products)
            ..where(
              (p) =>
                  p.userId.equals(_userId) & p.deletedAt.isNull() & filter(p),
            )
            ..limit(1))
          .getSingleOrNull();

  // Issues

  Future<void> _addIssue(String productId, String field, Object? yours) => _db
      .into(_db.syncIssues)
      .insertOnConflictUpdate(
        SyncIssuesCompanion.insert(
          userId: _userId,
          productId: productId,
          field: field,
          yours: jsonEncode(yours),
        ),
      );

  Stream<List<ProductIssue>> watchIssues() {
    final query = _db.select(_db.syncIssues).join([
      innerJoin(
        _db.products,
        _db.products.id.equalsExp(_db.syncIssues.productId),
      ),
    ])..where(_db.syncIssues.userId.equals(_userId));
    return query.watch().map((results) {
      final byProduct = <String, (ProductRow, List<SyncIssueRow>)>{};
      for (final result in results) {
        final product = result.readTable(_db.products);
        byProduct
            .putIfAbsent(product.id, () => (product, []))
            .$2
            .add(result.readTable(_db.syncIssues));
      }
      return [
        for (final (row, issues) in byProduct.values)
          ProductIssue(
            product: toProduct(row),
            deleted: row.deletedAt != null,
            rejected: issues.any((issue) => issue.field == _rejected),
            saved: fieldsOfRow(row),
            yours: _values(issues),
          ),
      ];
    });
  }

  static Map<String, Object?> _values(List<SyncIssueRow> issues) => {
    for (final issue in issues)
      if (issue.field != _rejected) issue.field: jsonDecode(issue.yours),
  };

  Future<void> keepSaved(String productId) =>
      (_db.delete(_db.syncIssues)..where(
            (i) => i.userId.equals(_userId) & i.productId.equals(productId),
          ))
          .go();

  /// Applies the user's values again, now on top of what the server has.
  Future<void> useMine(String productId) => _db.transaction(() async {
    final row = await _db.productRow(_userId, productId);
    final issues =
        await (_db.select(_db.syncIssues)..where(
              (i) => i.userId.equals(_userId) & i.productId.equals(productId),
            ))
            .get();
    await keepSaved(productId);
    if (row == null) return;

    final current = fieldsOfRow(row);
    final yours = _values(issues);
    final merged = {...current, ...yours};
    final imageChanged = yours.containsKey(imageKeyField);
    if (row.deletedAt != null) {
      await _db.enqueue(_userId, productId, OperationType.restore);
    }
    await _db.updateProduct(
      _userId,
      productId,
      companionOf(merged).copyWith(
        deletedAt: const Value(null),
        updatedAt: Value(_now()),
        receiptImageKey: imageChanged
            ? Value(yours[imageKeyField] as String?)
            : const Value.absent(),
        receiptImage: imageChanged ? const Value(null) : const Value.absent(),
        imagePending: imageChanged ? const Value(false) : const Value.absent(),
      ),
    );
    await _db.enqueueChanges(_userId, productId, {
      for (final MapEntry(:key, :value) in yours.entries)
        if (value != current[key]) key: (base: current[key], value: value),
    });
  });
}

/// Null while nobody is signed in.
final syncStoreProvider = Provider<SyncStore?>((ref) {
  final userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return null;
  return SyncStore(
    ref.watch(databaseProvider),
    userId,
    ref.watch(clockProvider),
  );
});

final _userIssuesProvider = StreamProvider.autoDispose
    .family<List<ProductIssue>, SyncStore>(
      (ref, store) => store.watchIssues(),
      retry: (_, _) => null,
    );

final productIssuesProvider = Provider<List<ProductIssue>>((ref) {
  final store = ref.watch(syncStoreProvider);
  if (store == null) return const [];
  return ref.watch(_userIssuesProvider(store)).value ?? const [];
});
