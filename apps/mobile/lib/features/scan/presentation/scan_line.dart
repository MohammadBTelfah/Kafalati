import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// A line that moves over the receipt while it is being read.
class ScanLine extends StatefulWidget {
  const ScanLine({required this.child, super.key});

  final Widget child;

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _LinePainter(_controller, context.colors.primary),
    child: widget.child,
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.position, this.color) : super(repaint: position);

  final Animation<double> position;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final y = Curves.easeInOut.transform(position.value) * size.height;
    canvas
      ..drawRect(
        Rect.fromLTRB(0, 0, size.width, y),
        Paint()..color = color.withValues(alpha: 0.12),
      )
      ..drawRect(
        Rect.fromCenter(
          center: Offset(size.width / 2, y),
          width: size.width,
          height: 3,
        ),
        Paint()..color = color,
      );
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.color != color;
}
