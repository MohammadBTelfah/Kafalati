import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/media/photo_picker.dart';
import '../../../core/storage/receipt_files.dart';
import '../../../core/time/today.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../settings/data/product_export.dart';
import '../domain/product.dart';
import 'product_repository.dart';

/// Null while nobody is signed in.
final productRepositoryProvider = Provider<ProductRepository?>((ref) {
  final userId = ref.watch(signedInUserIdProvider);
  if (userId == null) return null;
  return ProductRepository(
    ref.watch(databaseProvider),
    userId,
    ref.watch(clockProvider),
  );
});

/// Kept apart per user, so one user's products never flash up for the next one.
final _userProductsProvider = StreamProvider.autoDispose
    .family<List<Product>, ProductRepository>(
      (ref, repository) => repository.watchAll(),
      retry: (_, _) => null,
    );

/// The signed-in user's products, nearest warranty end first.
final productsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return repository == null
      ? const AsyncLoading()
      : ref.watch(_userProductsProvider(repository));
});

/// Deletes the images of products that were deleted, replaced or never saved, and what other
/// apps were given. Runs when the
/// app opens and after logging out, when nothing can be undone any more. New files are spared
/// unless [all] is set: sync may have saved one whose product is about to be written.
final cleanUpProvider = Provider<Future<void> Function({bool all})>(
  (ref) =>
      ({all = false}) => _cleanUp(ref, all: all),
);

Future<void> _cleanUp(Ref ref, {required bool all}) async {
  final database = ref.read(databaseProvider);
  final files = ref.read(receiptFilesProvider);
  final picker = ref.read(photoPickerProvider);
  final sharer = ref.read(fileSharerProvider);
  try {
    await files.deleteExcept(
      await database.receiptImages(),
      olderThan: all ? Duration.zero : const Duration(minutes: 5),
    );
    await picker.deleteCopies();
    await sharer.deleteCopies();
  } on Exception catch (error) {
    debugPrint('Old receipt images were not deleted: $error');
  }
}

/// Tries again after the database failed to open.
void reloadProducts(WidgetRef ref) => ref.invalidate(databaseProvider);

/// Null when the product does not exist or was deleted.
final productProvider = Provider.autoDispose
    .family<AsyncValue<Product?>, String>(
      (ref, id) => ref
          .watch(productsProvider)
          .whenData(
            (products) => products.where((p) => p.id == id).firstOrNull,
          ),
    );
