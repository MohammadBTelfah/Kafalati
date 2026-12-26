import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/text/digits.dart';
import '../../../l10n/app_localizations.dart';
import '../data/product_providers.dart';
import '../domain/product.dart';

/// Deletes at once and offers to undo it. The page it was called from may close meanwhile.
Future<void> deleteProduct(
  BuildContext context,
  WidgetRef ref,
  Product product,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context)..clearSnackBars();
  final repository = ref.read(productRepositoryProvider)!;
  void failed() =>
      messenger.showSnackBar(SnackBar(content: Text(l10n.errorSave)));
  try {
    await repository.delete(product.id);
  } on Exception {
    failed();
    return;
  }
  messenger.showSnackBar(
    SnackBar(
      content: Text(l10n.productDeleted(isolate(product.name))),
      duration: const Duration(seconds: 8),
      persist: false,
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () async {
          try {
            await repository.restore(product.id);
          } on Exception {
            failed();
          }
        },
      ),
    ),
  );
}
