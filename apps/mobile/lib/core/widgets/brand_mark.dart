import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The logo for the header color. The same shape as docs/brand/mark-on-dark.svg.
class BrandMark extends StatelessWidget {
  const BrandMark({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(context.colors),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.colors);

  final AppColors colors;

  static final _paper = _buildPaper();
  static final _check = Path()
    ..addPolygon(const [
      Offset(44.34, 93.66),
      Offset(55.66, 82.34),
      Offset(72, 98.69),
      Offset(106.34, 64.34),
      Offset(117.66, 75.66),
      Offset(72, 121.31),
    ], true);

  static Path _buildPaper() {
    final path = Path()
      ..moveTo(38, 14)
      ..lineTo(122, 14)
      ..arcToPoint(const Offset(130, 22), radius: const Radius.circular(8))
      ..lineTo(130, 134);
    for (var x = 130.0; x > 30; x -= 20) {
      path
        ..lineTo(x - 10, 146)
        ..lineTo(x - 20, 134);
    }
    return path
      ..lineTo(30, 22)
      ..arcToPoint(const Offset(38, 14), radius: const Radius.circular(8))
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160);
    final print = Paint()..color = AppColors.light.header;
    canvas
      ..drawPath(_paper, Paint()..color = colors.onHeader)
      ..drawRect(const Rect.fromLTRB(48, 31, 112, 39), print)
      ..drawRect(const Rect.fromLTRB(82, 47, 112, 55), print)
      ..drawPath(_check, Paint()..color = colors.accent);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.colors != colors;
}
