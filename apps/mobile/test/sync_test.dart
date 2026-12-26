import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/features/auth/presentation/auth_controller.dart';
import 'package:kafalati/features/products/data/product_providers.dart';
import 'package:kafalati/features/products/data/product_repository.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/sync/data/sync_store.dart';
import 'package:kafalati/features/sync/domain/product_issue.dart';
import 'package:kafalati/features/sync/presentation/sync_controller.dart';

import 'fake_api.dart';
import 'products.dart';

/// One phone, signed in to the account that all phones of a test share.
class Phone {
  Phone._(this._container);

  static Future<Phone> start(FakeApi api) async {
    final container = createContainer(
      api,
      storage: {'session': api.savedSession()},
    );
    await container.read(authControllerProvider.future);
    final phone = Phone._(container);
    await phone.sync();
    return phone;
  }

  final ProviderContainer _container;

  ProductRepository get products => _container.read(productRepositoryProvider)!;
  SyncStore get store => _container.read(syncStoreProvider)!;
  SyncController get controller =>
      _container.read(syncControllerProvider.notifier);
  SyncState get state => _container.read(syncControllerProvider);
  Future<void> sync() => controller.sync();
  Future<List<Product>> all() => products.watchAll().first;
  Future<Product> get(String id) async =>
      (await all()).singleWhere((p) => p.id == id);
  Future<List<ProductIssue>> issues() => store.watchIssues().first;
  Future<int> pending() => store.watchPending().first;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Two phones have two databases.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FakeApi api;
  late Phone phone;
  late Phone tablet;
  setUp(() async {
    api = FakeApi();
    phone = await Phone.start(api);
    tablet = await Phone.start(api);
  });

  /// A product that both devices have.
  Future<Product> shared({String? image}) async {
    final product = endingIn(50, api.now).copyWith(price: 12500);
    await phone.products.save(product.copyWith(receiptImage: image));
    await phone.sync();
    await tablet.sync();
    return tablet.get(product.id);
  }

  test('a new product with its image reaches the other device', () async {
    final file = await api.receipts.save(photoBytes);
    final product = await shared(image: file);
    expect(product.name, 'ثلاجة');
    expect(product.receiptImage, isNot(file));
    expect(await api.receipts.read(product.receiptImage!), photoBytes);
    expect(await phone.pending(), 0);
    expect(phone.state.error, isNull);
  });

  test('fetches many products page by page', () async {
    for (var i = 0; i < 25; i++) {
      await phone.products.save(endingIn(50 + i, api.now, name: '$i'));
    }
    await phone.sync();
    await tablet.sync();
    expect(await tablet.all(), hasLength(25));
  });

  test('changes made offline wait, and are sent in order later', () async {
    api.offline = true;
    final product = endingIn(50, api.now);
    await phone.products.save(product);
    await phone.products.save(product.copyWith(name: 'غسالة'));
    await phone.sync();
    expect(phone.state.error, 'OFFLINE');
    expect(await phone.pending(), 2);
    expect((await phone.get(product.id)).name, 'غسالة');

    api.offline = false;
    await phone.sync();
    expect(await phone.pending(), 0);
    expect(api.server.products[product.id]!['name'], 'غسالة');
  });

  test('sends again after a lost answer, and nothing happens twice', () async {
    final product = await shared();
    api.loseAnswer = true;
    await phone.products.save(product.copyWith(name: 'غسالة'));
    await phone.sync();
    expect(phone.state.error, isNotNull);

    // The tablet changes the name in the meantime.
    await tablet.sync();
    final onTablet = await tablet.get(product.id);
    await tablet.products.save(onTablet.copyWith(name: 'فرن'));
    await tablet.sync();

    await phone.sync();
    expect((await phone.get(product.id)).name, 'فرن');
    expect(await phone.issues(), isEmpty);
    expect(
      api.server.received.length,
      greaterThan(api.server.received.toSet().length),
    );
  });

  test('merges different fields, and asks about the same field', () async {
    final product = await shared();
    await tablet.products.save(product.copyWith(name: 'فرن', price: 9000));
    await tablet.sync();
    await phone.products.save(
      product.copyWith(name: 'غسالة', store: 'سمارت باي', receiptImage: null),
    );
    await phone.sync();

    var mine = await phone.get(product.id);
    expect((mine.name, mine.store, mine.price), ('فرن', 'سمارت باي', 9000));
    expect((await phone.issues()).single.yours, {'name': 'غسالة'});

    await phone.store.useMine(product.id);
    await phone.sync();
    await tablet.sync();
    mine = await tablet.get(product.id);
    expect((mine.name, mine.store), ('غسالة', 'سمارت باي'));
    expect(await phone.issues(), isEmpty);
  });

  test('never mixes a price with a currency from another device', () async {
    final product = await shared();
    await tablet.products.save(product.copyWith(price: 1700, currency: 'USD'));
    await tablet.sync();
    await phone.products.save(product.copyWith(price: 13000));
    await phone.sync();
    final now = await phone.get(product.id);
    expect((now.price, now.currency), (1700, 'USD'));
    expect((await phone.issues()).single.yours, {
      'price': 13000,
      'currency': 'JOD',
    });
  });

  test('a form that was open does not undo a change from elsewhere', () async {
    final original = await shared();
    await tablet.products.save(original.copyWith(price: 9000));
    await tablet.sync();
    await phone.sync();
    // The form on the phone still shows the old price.
    await phone.products.save(
      original.copyWith(name: 'غسالة', receiptImage: null),
      original: original,
    );
    await phone.sync();
    final now = await phone.get(original.id);
    expect((now.name, now.price), ('غسالة', 9000));
    expect(await phone.issues(), isEmpty);
  });

  test('a deletion wins, but the edit can bring the product back', () async {
    final product = await shared();
    await tablet.products.delete(product.id);
    await tablet.sync();
    await phone.products.save(product.copyWith(name: 'غسالة'));
    await phone.sync();
    expect(await phone.all(), isEmpty);
    expect((await phone.issues()).single.deleted, isTrue);

    await phone.store.useMine(product.id);
    await phone.sync();
    await tablet.sync();
    expect((await tablet.get(product.id)).name, 'غسالة');
  });

  test('undoing a deletion works after it was sent', () async {
    final product = await shared();
    await phone.products.delete(product.id);
    await phone.sync();
    await tablet.sync();
    expect(await tablet.all(), isEmpty);
    await phone.products.restore(product.id);
    await phone.sync();
    await tablet.sync();
    expect(await tablet.all(), hasLength(1));
  });

  test(
    'a new image replaces the old one everywhere, then is removed',
    () async {
      final product = await shared(image: await api.receipts.save(photoBytes));
      final old = product.receiptImage;
      final file = await api.receipts.save(photoBytes);
      await tablet.products.save(product.copyWith(receiptImage: file));
      await tablet.sync();
      await phone.sync();
      final onPhone = await phone.get(product.id);
      expect(onPhone.receiptImage, isNotNull);
      expect(onPhone.receiptImage, isNot(old));
      expect(
        api.server.products[product.id]!['receiptImageKey'],
        endsWith('/2'),
      );

      await phone.products.save(onPhone.copyWith(receiptImage: null));
      await phone.sync();
      await tablet.sync();
      expect((await tablet.get(product.id)).receiptImage, isNull);
      expect(await phone.issues(), isEmpty);
    },
  );

  test('two new images for one product: the second one asks', () async {
    final product = await shared();
    for (final device in [tablet, phone]) {
      final file = await api.receipts.save(photoBytes);
      await device.products.save(product.copyWith(receiptImage: file));
    }
    await tablet.sync();
    await phone.sync();
    expect(api.server.products[product.id]!['receiptImageKey'], endsWith('/1'));
    expect((await phone.issues()).single.yours.keys, ['receiptImageKey']);
    await phone.store.useMine(product.id);
    await phone.sync();
    expect(api.server.products[product.id]!['receiptImageKey'], endsWith('/2'));
    expect((await phone.get(product.id)).receiptImage, isNotNull);
  });

  test(
    'a file that is not an image stays on the phone, without a loop',
    () async {
      api.rejectReceipts = true;
      final file = await api.receipts.save(photoBytes);
      final product = endingIn(50, api.now).copyWith(receiptImage: file);
      await phone.products.save(product);
      await phone.sync();
      expect((await phone.get(product.id)).receiptImage, file);
      expect(await phone.pending(), 0);
    },
  );

  test('a refused product stays on the phone and can be sent again', () async {
    api.server.rejectAll = true;
    final product = endingIn(50, api.now);
    await phone.products.save(product);
    await phone.sync();
    expect((await phone.issues()).single.rejected, isTrue);
    expect(await phone.all(), [product]);

    api.server.rejectAll = false;
    await phone.products.save(product.copyWith(name: 'غسالة'));
    await phone.sync();
    expect(api.server.products[product.id]!['name'], 'غسالة');
  });

  test('nothing is written after logging out', () async {
    final product = endingIn(50, api.now);
    await phone.products.save(product);
    final running = phone.sync();
    await phone.controller.stop();
    await phone.products.clear();
    await running;
    await phone.sync();
    expect(await phone.all(), isEmpty);
    expect(await phone.pending(), 0);
  });
}
