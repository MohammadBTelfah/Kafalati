import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product.dart';
import 'status_label.dart';

/// The product that was saved a moment ago. Its page stamps it once and clears this.
class JustSaved extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? productId) => state = productId;
}

final justSavedProvider = NotifierProvider<JustSaved, String?>(JustSaved.new);

/// The warranty status as a rubber stamp. Comes down with a small knock after saving.
class WarrantyStamp extends ConsumerStatefulWidget {
  const WarrantyStamp({
    required this.productId,
    required this.status,
    required this.color,
    super.key,
  });

  final String productId;
  final WarrantyStatus status;
  final Color color;

  @override
  ConsumerState<WarrantyStamp> createState() => _WarrantyStampState();
}

class _WarrantyStampState extends ConsumerState<WarrantyStamp>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: ref.read(justSavedProvider) == widget.productId ? 0 : 1,
  );

  /// Starts once the page has almost arrived.
  late final _down = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.5, 1, curve: Curves.easeInCubic),
  );

  @override
  void dispose() {
    _down.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _stamp() async {
    if (!mounted || ref.read(justSavedProvider) != widget.productId) return;
    ref.read(justSavedProvider.notifier).set(null);
    // The page may still be scrolled down to the edit button.
    Scrollable.of(context).position.jumpTo(0);
    if (reduceMotion(context)) {
      _controller.value = 1;
    } else {
      try {
        await _controller.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    await HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    // Watching also covers a page that was waiting below the form.
    if (ref.watch(justSavedProvider) == widget.productId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _stamp());
    }
    final color = widget.color;
    return FadeTransition(
      opacity: _down,
      alwaysIncludeSemantics: true,
      child: ScaleTransition(
        scale: Tween(begin: 1.8, end: 1.0).animate(_down),
        child: Transform.rotate(
          angle: -0.07,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 2.5),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(widget.status.icon, size: 20, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    widget.status.label(AppLocalizations.of(context)),
                    style: Theme.of(context).textTheme.titleMedium!
                        .copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How much of the warranty is left, as part of a circle. The words next to it say the same,
/// so screen readers skip it.
class WarrantyRing extends StatelessWidget {
  const WarrantyRing({
    required this.left,
    required this.color,
    required this.icon,
    super.key,
  });

  /// From 0 to 1.
  final double left;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 0.0, end: left),
    duration: reduceMotion(context)
        ? Duration.zero
        : const Duration(milliseconds: 600),
    curve: Curves.easeOutCubic,
    builder: (context, value, _) => CustomPaint(
      painter: _RingPainter(value, color, context.colors.border),
      child: SizedBox.square(
        dimension: 88,
        child: Icon(icon, size: 32, color: context.colors.text),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.value, this.color, this.track);

  final double value;
  final Color color;
  final Color track;

  static const _width = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..color = track;
    paint.strokeCap = StrokeCap.round;
    final circle = (Offset.zero & size).deflate(_width / 2);
    canvas
      ..drawOval(circle, paint)
      ..drawArc(
        circle,
        -math.pi / 2,
        2 * math.pi * value,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}
