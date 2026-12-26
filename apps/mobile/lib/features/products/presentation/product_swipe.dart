import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/tear.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/swipe_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product.dart';
import 'delete_product.dart';

/// Edit and delete behind a product on the home screen.
class ProductSwipe extends ConsumerStatefulWidget {
  const ProductSwipe({
    required this.product,
    required this.child,
    this.swipe = true,
    super.key,
  });

  final Product product;
  final Widget child;
  final bool swipe;

  @override
  ConsumerState<ProductSwipe> createState() => _ProductSwipeState();
}

class _ProductSwipeState extends ConsumerState<ProductSwipe> {
  final _picture = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return SwipeActions(
      swipe: widget.swipe,
      actions: [
        SwipeAction(
          icon: Icons.edit_outlined,
          label: l10n.edit,
          color: colors.text,
          background: colors.border,
          onTap: () => context.go(Routes.editProduct(widget.product.id)),
        ),
        SwipeAction(
          icon: Icons.delete_outline,
          label: l10n.delete,
          color: colors.expiredText,
          background: colors.expiredBackground,
          onTap: () {
            tearAway(_picture);
            unawaited(deleteProduct(context, ref, widget.product));
          },
        ),
      ],
      child: RepaintBoundary(key: _picture, child: widget.child),
    );
  }
}
