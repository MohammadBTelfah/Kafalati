import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// A sheet of receipt paper: straight sides and a torn, perforated bottom edge. It stays bright
/// in the dark theme, so whatever is printed on it must take its colors from the builder's
/// context.
class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({
    required this.builder,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 32),
    this.onTap,
    super.key,
  });

  final WidgetBuilder builder;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.light,
    child: Builder(
      builder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: context.colors.surface,
          shape: ReceiptBorder(side: BorderSide(color: context.colors.border)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const ReceiptBorder(),
            child: Padding(padding: padding, child: builder(context)),
          ),
        ),
      ),
    ),
  );
}

/// A quiet surface for forms, settings and lists of details.
class Panel extends StatelessWidget {
  const Panel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.colors.border),
    ),
    child: Padding(padding: padding, child: child),
  );
}

/// A message on a tinted surface.
class Notice extends StatelessWidget {
  const Notice({
    required this.color,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    super.key,
  });

  final Color color;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class ReceiptBorder extends OutlinedBorder {
  const ReceiptBorder({super.side});

  static const _toothWidth = 12.0;
  static const _toothHeight = 6.0;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    // Whole teeth only, so both corners look the same at any width.
    final teeth = math.max(1, (rect.width / _toothWidth).round());
    final step = rect.width / teeth;
    final path = Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - _toothHeight);
    for (var i = 0; i < teeth; i++) {
      final x = rect.right - i * step;
      path
        ..lineTo(x - step / 2, rect.bottom)
        ..lineTo(x - step, rect.bottom - _toothHeight);
    }
    return path..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  ReceiptBorder copyWith({BorderSide? side}) =>
      ReceiptBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => ReceiptBorder(side: side.scale(t));
}

/// The dashed line printed between the parts of a receipt.
class PrintedLine extends StatelessWidget {
  const PrintedLine({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _DashPainter(context.colors.textSecondary),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + 4, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
