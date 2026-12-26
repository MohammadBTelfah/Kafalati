import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/today.dart';
import '../../../l10n/app_localizations.dart';
import '../../scan/presentation/receipt_image.dart';
import '../domain/product.dart';
import 'product_format.dart';
import 'status_label.dart';
import 'time_left_text.dart';

/// One line of the products list.
class ProductRow extends ConsumerWidget {
  const ProductRow(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final status = product.status(today);
    return MergeSemantics(
      // The page is painted behind the list, so the press effect needs its own layer.
      child: PressScale(
        scale: 0.98,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => context.go(Routes.product(product.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.receiptImage case final image?)
                    ReceiptPreview(image)
                  else
                    _CategoryTile(product.category),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        if (product.store case final store?)
                          Text(
                            store,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium,
                          ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusLabel(
                              status,
                              urgent: lastWeek(product, today),
                            ),
                            Text(
                              timeLeft(product, today, l10n),
                              style: text.bodyMedium!.copyWith(
                                color: context.colors.text,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        WarrantyBar(
                          left: warrantyShare(product, today),
                          color: warrantyColor(product, today, context.colors),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stands where the receipt image would be. The same width keeps all names on one line.
class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category);

  final ProductCategory category;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 56,
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.colors.border),
    ),
    child: Icon(category.icon, color: context.colors.primary),
  );
}
