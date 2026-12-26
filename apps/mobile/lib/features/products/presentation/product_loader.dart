import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../l10n/app_localizations.dart';
import '../data/product_providers.dart';
import '../domain/product.dart';
import 'message_paper.dart';

/// Shows the product with [id], or what is wrong when it cannot be shown.
class ProductLoader extends ConsumerWidget {
  const ProductLoader({required this.id, required this.builder, super.key});

  final String id;
  final Widget Function(Product product) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(productProvider(id))) {
      AsyncValue(hasError: true) => LoadErrorPaper(
        onRetry: () => reloadProducts(ref),
      ),
      AsyncValue(value: final product?) => builder(product),
      AsyncValue(hasValue: true) => MessagePaper(
        title: l10n.productMissingTitle,
        body: l10n.productMissingBody,
        action: OutlinedButton(
          onPressed: () => context.go(Routes.home),
          child: Text(l10n.backHome),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class LoadErrorPaper extends StatelessWidget {
  const LoadErrorPaper({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MessagePaper(
      title: l10n.errorLoad,
      body: l10n.errorUnknown,
      action: OutlinedButton(onPressed: onRetry, child: Text(l10n.retry)),
    );
  }
}
