import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/products/data/outbox.dart';
import '../../features/products/data/product_fields.dart';
import '../../features/products/domain/product.dart';
import '../time/calendar_date.dart';

part 'app_database.g.dart';

class _DateConverter extends TypeConverter<CalendarDate, String> {
  const _DateConverter();

  @override
  CalendarDate fromSql(String fromDb) => CalendarDate.parse(fromDb);

  @override
  String toSql(CalendarDate value) => '$value';
}

class _CategoryConverter extends TypeConverter<ProductCategory, String> {
  const _CategoryConverter();

  @override
  ProductCategory fromSql(String fromDb) => ProductCategory.fromKey(fromDb);

  @override
  String toSql(ProductCategory value) => value.key;
}

@DataClassName('ProductRow')
@TableIndex(name: 'products_user', columns: {#userId})
class Products extends Table {
  TextColumn get id => text()();

  /// Two people may use the app on one phone, so every query is limited to one user.
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get category => text().map(const _CategoryConverter())();
  TextColumn get store => text().nullable()();
  IntColumn get price => integer().nullable()();
  TextColumn get currency => text()();
  TextColumn get purchaseDate => text().map(const _DateConverter())();
  IntColumn get warrantyMonths => integer()();
  TextColumn get serialNumber => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get receiptImage => text().nullable()();

  /// The image's name on the server. With [imagePending], the image that is being replaced.
  TextColumn get receiptImageKey => text().nullable()();

  /// The file still has to be uploaded.
  BoolColumn get imagePending => boolean().withDefault(const Constant(false))();

  /// The server has this product.
  BoolColumn get onServer => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// Deleted products stay as records, so they can be restored and later synced.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Changes that the server does not have yet, in the order they were made.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get position => integer().autoIncrement()();
  TextColumn get opId => text().unique()();
  TextColumn get userId => text()();
  TextColumn get productId => text()();
  TextColumn get type => textEnum<OperationType>()();

  /// JSON. All fields for a new product, or the value before and after for each change.
  TextColumn get payload => text()();
}

/// How far each user has read the server's changes.
class SyncCursors extends Table {
  TextColumn get userId => text()();
  IntColumn get cursor => integer()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

/// The user's values that lost against a change from another device.
@DataClassName('SyncIssueRow')
class SyncIssues extends Table {
  TextColumn get userId => text()();
  TextColumn get productId => text()();
  TextColumn get field => text()();

  /// JSON.
  TextColumn get yours => text()();

  @override
  Set<Column<Object>> get primaryKey => {productId, field};
}

/// Everything the screens show comes from here, so the app works without a connection.
@DriftDatabase(tables: [Products, Outbox, SyncCursors, SyncIssues])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'kafalati'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.addColumn(products, products.receiptImage);
      if (from < 3) {
        await migrator.addColumn(products, products.receiptImageKey);
        await migrator.addColumn(products, products.imagePending);
        await migrator.addColumn(products, products.onServer);
        await migrator.createTable(outbox);
        await migrator.createTable(syncCursors);
        await migrator.createTable(syncIssues);
        await _sendEverything();
      }
    },
  );

  /// Products from before sync existed are only on this phone.
  Future<void> _sendEverything() async {
    await (delete(products)..where((p) => p.deletedAt.isNotNull())).go();
    await (update(products)..where((p) => p.receiptImage.isNotNull())).write(
      const ProductsCompanion(imagePending: Value(true)),
    );
    for (final row in await select(products).get()) {
      await enqueue(row.userId, row.id, OperationType.create, fieldsOfRow(row));
    }
  }

  /// The images in use, by all users of this phone.
  Future<Set<String>> receiptImages() async {
    final query = selectOnly(products)
      ..addColumns([products.receiptImage])
      ..where(products.receiptImage.isNotNull() & products.deletedAt.isNull());
    final rows = await query.get();
    return {for (final row in rows) row.read(products.receiptImage)!};
  }
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});
