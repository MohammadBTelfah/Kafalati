import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/tear.dart';
import '../../../core/router/routes.dart';
import '../../../core/text/digits.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/action_bar.dart';
import '../../../core/widgets/action_tile.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../../reminders/domain/reminder.dart';
import '../../reminders/presentation/reminder_controller.dart';
import '../../reminders/presentation/reminders_off_notice.dart';
import '../../scan/presentation/receipt_image.dart';
import '../domain/product.dart';
import 'delete_product.dart';
import 'product_format.dart';
import 'product_loader.dart';
import 'status_label.dart';
import 'time_left_text.dart';
import 'warranty_stamp.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    // Empty while the page of a product that was just deleted is leaving.
    body: ModalRoute.isCurrentOf(context) ?? true
        ? ProductLoader(id: id, builder: _Details.new)
        : null,
  );
}

class _Details extends ConsumerStatefulWidget {
  const _Details(this.product);

  final Product product;

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  final _paper = GlobalKey();

  Product get product => widget.product;

  void _delete() {
    tearAway(_paper);
    unawaited(deleteProduct(context, ref, product));
    // Leaves at once, so this page never shows the product as missing.
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final status = product.status(today);
    final reminders = remindersFor(
      product,
      ref.watch(clockProvider)(),
      ref.watch(reminderDaysProvider) ?? defaultReminderDays,
    );
    final remindersOff = ref.watch(reminderControllerProvider) == false;
    const line = Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: PrintedLine(),
    );

    return Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Lets people copy a serial number.
                      RepaintBoundary(
                        key: _paper,
                        child: SelectionArea(
                          child: ReceiptPaper(
                            builder: (context) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    product.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      product.category.icon,
                                      size: 20,
                                      color: context.colors.textSecondary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        product.category.label(l10n),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                if (product.receiptImage case final name?) ...[
                                  const SizedBox(height: 20),
                                  SavedReceipt(name),
                                ] else if (product.receiptWaiting) ...[
                                  const SizedBox(height: 20),
                                  Text(
                                    l10n.receiptWaiting,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ],
                                line,
                                _TimeLeft(product, today),
                                const SizedBox(height: 16),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: WarrantyStamp(
                                    productId: product.id,
                                    status: status,
                                    color: warrantyColor(
                                      product,
                                      today,
                                      context.colors,
                                    ),
                                  ),
                                ),
                                line,
                                PrintedField(
                                  l10n.warrantyEndLabel,
                                  formatDate(product.warrantyEnd, l10n),
                                ),
                                PrintedField(
                                  l10n.purchaseDateLabel,
                                  formatDate(product.purchaseDate, l10n),
                                ),
                                PrintedField(
                                  l10n.warrantyLabel,
                                  warrantyLength(product.warrantyMonths, l10n),
                                ),
                                if (product.store case final store?)
                                  PrintedField(l10n.storeLabel, store),
                                if (product.price case final price?)
                                  PrintedField(
                                    l10n.priceLabel,
                                    formatPrice(price, product.currency, l10n),
                                  ),
                                if (product.serialNumber case final serial?)
                                  PrintedField(
                                    l10n.serialLabel,
                                    isolate(serial),
                                  ),
                                if (product.notes case final notes?)
                                  PrintedField(l10n.notesLabel, notes),
                                if (!remindersOff || reminders.isEmpty)
                                  PrintedField(
                                    l10n.remindersLabel,
                                    reminders.isEmpty
                                        ? l10n.reminderNone
                                        : [
                                            for (final reminder in reminders)
                                              formatDate(
                                                CalendarDate.fromDateTime(
                                                  reminder.time,
                                                ),
                                                l10n,
                                              ),
                                          ].join('\n'),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (remindersOff && reminders.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        const RemindersOffNotice(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        ActionBar(
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.expiredText,
                  ),
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.delete),
                ),
              ),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => context.go(Routes.editProduct(product.id)),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.edit),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The time left with its ring. The ring moves above very large text, which needs the width.
class _TimeLeft extends StatelessWidget {
  const _TimeLeft(this.product, this.today);

  final Product product;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final color = warrantyColor(product, today, context.colors);
    final ring = WarrantyRing(
      left: warrantyShare(product, today),
      color: color,
      icon: product.category.icon,
    );
    final words = TimeLeftText(product: product, today: today, color: color);
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [ring, words],
      );
    }
    return Row(
      spacing: 16,
      children: [
        Expanded(child: words),
        ring,
      ],
    );
  }
}
