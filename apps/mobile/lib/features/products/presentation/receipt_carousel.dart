import 'dart:async';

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
import 'product_swipe.dart';
import 'status_label.dart';
import 'time_left_text.dart';
import 'warranty_stamp.dart';

/// The receipts of the warranties that end first, side by side. They pass by on their
/// own, and wait while a finger is on them.
class ReceiptCarousel extends StatefulWidget {
  const ReceiptCarousel({
    required this.products,
    required this.today,
    super.key,
  });

  /// The nearest end comes first.
  final List<Product> products;
  final CalendarDate today;

  /// The list below has the rest.
  static const maxReceipts = 8;

  @override
  State<ReceiptCarousel> createState() => _ReceiptCarouselState();
}

class _ReceiptCarouselState extends State<ReceiptCarousel> {
  final _scroll = ScrollController();
  Timer? _timer;
  bool _forward = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _timer = null;
    // Moving content is hard to follow with a screen reader.
    if (reduceMotion(context) || MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _start();
  }

  void _start() =>
      _timer = Timer.periodic(const Duration(seconds: 3), (_) => _next());

  /// Only if it was moving before the touch.
  void _resume() {
    if (_timer == null) return;
    _timer!.cancel();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  double get _page =>
      _scroll.hasClients && _scroll.position.hasContentDimensions
      ? _scroll.offset / _scroll.position.viewportDimension
      : 0;

  void _next() {
    // Waits while another page is in front.
    if (!TickerMode.valuesOf(context).enabled ||
        !(ModalRoute.isCurrentOf(context) ?? true)) {
      return;
    }
    final page = _page.round();
    // Turns around at both ends, so it never rushes past all receipts at once.
    if (page >= widget.products.length - 1) _forward = false;
    if (page <= 0) _forward = true;
    final next = page + (_forward ? 1 : -1);
    unawaited(
      _scroll.animateTo(
        next * _scroll.position.viewportDimension,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Column(
      children: [
        Listener(
          onPointerDown: (_) => _timer?.cancel(),
          onPointerUp: (_) => _resume(),
          onPointerCancel: (_) => _resume(),
          child: LayoutBuilder(
            builder: (_, constraints) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              physics: const PageScrollPhysics(),
              // The next receipt looks out at the edge of the screen.
              clipBehavior: Clip.none,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (index, product) in widget.products.indexed)
                    SizedBox(
                      key: ValueKey(product.id),
                      width: constraints.maxWidth,
                      child: AnimatedBuilder(
                        animation: _scroll,
                        child: ProductSwipe(
                          product: product,
                          // Swiping turns to the next receipt here.
                          swipe: false,
                          child: WarrantyReceipt(
                            product: product,
                            today: widget.today,
                            nearest: index == 0,
                          ),
                        ),
                        builder: (context, child) {
                          final away = (index - _page).clamp(-1.0, 1.0);
                          return Transform.translate(
                            offset: Offset(direction * away * 8, 0),
                            // Like loose paper on a table.
                            child: Transform.rotate(
                              angle: reduceMotion(context)
                                  ? 0
                                  : direction * away * 0.03,
                              alignment: Alignment.bottomCenter,
                              child: child,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _scroll,
            builder: (context, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                for (final (index, _) in widget.products.indexed)
                  _Dot(near: (1 - (index - _page).abs()).clamp(0.0, 1.0)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.near});

  /// 1 for the receipt in front.
  final double near;

  @override
  Widget build(BuildContext context) => Container(
    width: 6 + 14 * near,
    height: 6,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(3),
      color: Color.lerp(
        Theme.of(context).colorScheme.outline,
        context.colors.primary,
        near,
      ),
    ),
  );
}

/// A warranty as a receipt: how long it lasts and when it ends.
class WarrantyReceipt extends StatelessWidget {
  const WarrantyReceipt({
    required this.product,
    required this.today,
    this.nearest = true,
    super.key,
  });

  final Product product;
  final CalendarDate today;

  /// This warranty ends before all others.
  final bool nearest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = product.status(today);
    return PressScale(
      scale: 0.98,
      child: MergeSemantics(
        child: ReceiptPaper(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
          onTap: () => context.go(Routes.product(product.id)),
          builder: (context) {
            final text = Theme.of(context).textTheme;
            final color = warrantyColor(product, today, context.colors);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  nearest
                      ? l10n.nextToEnd
                      : product.store ?? product.category.label(l10n),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium,
                ),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    TimeLeftText(product: product, today: today, color: color),
                    WarrantyStamp(
                      productId: product.id,
                      status: status,
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WarrantyBar(left: warrantyShare(product, today), color: color),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: PrintedLine(),
                ),
                PrintedField(
                  l10n.warrantyEndLabel,
                  formatDate(product.warrantyEnd, l10n),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
