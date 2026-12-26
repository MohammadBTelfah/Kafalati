import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/receipt_paper.dart';

/// A blank receipt between the corners of a camera frame: what a good photo looks like.
class Viewfinder extends StatelessWidget {
  const Viewfinder({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      painter: _CornersPainter(context.colors.textSecondary),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
        child: SizedBox(
          width: 144,
          child: Transform.rotate(
            angle: -0.04,
            child: ReceiptPaper(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Ink(width: 72, height: 8),
                  const SizedBox(height: 16),
                  const PrintedLine(),
                  for (final (name, price) in const [
                    (48.0, 24.0),
                    (64.0, 16.0),
                    (40.0, 24.0),
                  ]) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Ink(width: name),
                        _Ink(width: price),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  const PrintedLine(),
                  const SizedBox(height: 16),
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _Ink(width: 48, height: 8),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Ink extends StatelessWidget {
  const _Ink({required this.width, this.height = 4});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    widthFactor: 1,
    child: Container(
      width: width,
      height: height,
      color: context.colors.textSecondary,
    ),
  );
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const length = 28.0;
    const radius = Radius.circular(12);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    // The same corner, mirrored to all four sides.
    final corner = Path()
      ..moveTo(0, length)
      ..lineTo(0, 12)
      ..arcToPoint(const Offset(12, 0), radius: radius)
      ..lineTo(length, 0);
    for (final (x, y) in const [
      (1.0, 1.0),
      (-1.0, 1.0),
      (1.0, -1.0),
      (-1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(x < 0 ? size.width : 0, y < 0 ? size.height : 0)
        ..scale(x, y)
        ..drawPath(corner, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_CornersPainter old) => old.color != color;
}
