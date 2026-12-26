import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/widgets/action_tile.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product.dart';
import 'product_format.dart';
import 'status_label.dart';

/// What the running warranties are worth, and when each of them ends.
class WarrantyOverview extends StatelessWidget {
  const WarrantyOverview({
    required this.covered,
    required this.today,
    required this.introduce,
    super.key,
  });

  /// Sorted by the end of the warranty.
  final List<Product> covered;
  final CalendarDate today;
  final bool introduce;

  @override
  Widget build(BuildContext context) {
    // Amounts in different currencies cannot be added.
    final values = <String, int>{};
    for (final product in covered) {
      if (product.price case final price?) {
        values.update(
          product.currency,
          (sum) => sum + price,
          ifAbsent: () => price,
        );
      }
    }
    // The receipt above already says when a single warranty ends.
    final timeline = covered.length > 1;
    if (values.isEmpty && !timeline) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (values.isNotEmpty)
              _Value(
                values: values,
                complete: covered.every((product) => product.price != null),
                introduce: introduce,
              ),
            if (values.isNotEmpty && timeline)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: PrintedLine(),
              ),
            if (timeline)
              _Timeline(covered: covered, today: today, introduce: introduce),
          ],
        ),
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({
    required this.values,
    required this.complete,
    required this.introduce,
  });

  final Map<String, int> values;
  final bool complete;
  final bool introduce;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.coveredValue, style: text.bodyMedium),
          for (final MapEntry(key: currency, value: sum) in values.entries)
            Semantics(
              label: formatPrice(sum, currency, l10n),
              excludeSemantics: true,
              child: TweenAnimationBuilder(
                tween: IntTween(
                  begin: introduce && !reduceMotion(context) ? 0 : sum,
                  end: sum,
                ),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => Text(
                  formatPrice(value, currency, l10n),
                  style: text.displaySmall!.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          if (!complete) Text(l10n.coveredValueSome, style: text.bodyMedium),
        ],
      ),
    );
  }
}

/// A line from today to the last warranty, with the products standing where theirs end.
class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.covered,
    required this.today,
    required this.introduce,
  });

  static const _pinWidth = 52.0;

  final List<Product> covered;
  final CalendarDate today;
  final bool introduce;

  Future<void> _open(BuildContext context, List<Product> products) async {
    final product = products.length == 1
        ? products.single
        : await showModalBottomSheet<Product>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: context.colors.surface,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(12),
                children: [
                  for (final product in products)
                    ActionTile(
                      icon: product.category.icon,
                      label: product.name,
                      onTap: () => Navigator.pop(context, product),
                    ),
                ],
              ),
            ),
          );
    if (product != null && context.mounted) {
      context.go(Routes.product(product.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final last = covered.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.timelineTitle, style: text.titleMedium),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            // Products that end close together share one place.
            final count = math.max(2, constraints.maxWidth ~/ _pinWidth);
            final days = math.max(1, last.daysLeft(today));
            final places = List.generate(count, (_) => <Product>[]);
            for (final product in covered.reversed) {
              var place = math.min(
                product.daysLeft(today) * count ~/ days,
                count - 1,
              );
              // Moves one place earlier if that one is free, so the order stays right.
              if (places[place].isNotEmpty &&
                  place > 0 &&
                  places[place - 1].isEmpty) {
                place--;
              }
              places[place].insert(0, product);
            }
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 3,
                  child: Container(height: 2, color: context.colors.border),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (index, products) in places.indexed)
                      Expanded(
                        child: products.isEmpty
                            ? const SizedBox.shrink()
                            : Entrance(
                                index: index,
                                play: introduce,
                                child: _Pin(
                                  products: products,
                                  today: today,
                                  onTap: () => _open(context, products),
                                ),
                              ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 16,
          children: [
            Text(l10n.today, style: text.bodyMedium),
            Text(formatDate(last.warrantyEnd, l10n), style: text.bodyMedium),
          ],
        ),
      ],
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({
    required this.products,
    required this.today,
    required this.onTap,
  });

  final List<Product> products;
  final CalendarDate today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // The first one ends first.
    final color = warrantyColor(products.first, today, colors);
    return Semantics(
      button: true,
      label: [
        for (final product in products)
          '${product.name}, ${timeLeft(product, today, l10n)}',
      ].join('\n'),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color, width: 1.5),
              ),
              child: products.length == 1
                  ? Icon(products.single.category.icon, color: colors.text)
                  : Text(
                      '${products.length}',
                      textScaler: TextScaler.noScaling,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
            ),
            Container(width: 2, height: 14, color: color),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }
}
