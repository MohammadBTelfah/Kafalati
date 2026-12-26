import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Shows a picture of the [RepaintBoundary] with this key being torn in two, above whatever
/// comes next. The picture takes no touches, so the app can move on at once.
void tearAway(GlobalKey paper) {
  final context = paper.currentContext;
  if (context == null || reduceMotion(context)) return;
  final boundary = context.findRenderObject()! as RenderRepaintBoundary;
  final overlay = Overlay.of(context, rootOverlay: true);
  final screen = overlay.context.findRenderObject()!;
  final origin = boundary.localToGlobal(Offset.zero, ancestor: screen);

  // Only the part inside the page is visible, not what has scrolled under the app bar.
  final page = Scrollable.of(context).context.findRenderObject()! as RenderBox;
  final visible = page.localToGlobal(Offset.zero, ancestor: screen) & page.size;
  final shown = visible.intersect(origin & boundary.size);
  if (shown.isEmpty) return;

  // Graphics chips have a largest picture size.
  final ratio = math.min(
    MediaQuery.devicePixelRatioOf(context),
    4000 / boundary.size.longestSide,
  );
  final image = boundary.toImageSync(pixelRatio: ratio);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(
      child: ExcludeSemantics(
        child: _Tear(
          image: image,
          paper: origin & boundary.size,
          clip: Rect.fromLTRB(
            visible.left,
            visible.top,
            visible.right,
            screen.paintBounds.bottom,
          ),
          tearAt: shown.center.dy - origin.dy,
          onDone: () => entry
            ..remove()
            ..dispose(),
        ),
      ),
    ),
  );
  overlay.insert(entry);
}

class _Tear extends StatefulWidget {
  const _Tear({
    required this.image,
    required this.paper,
    required this.clip,
    required this.tearAt,
    required this.onDone,
  });

  final ui.Image image;
  final Rect paper;
  final Rect clip;
  final double tearAt;
  final VoidCallback onDone;

  @override
  State<_Tear> createState() => _TearState();
}

class _TearState extends State<_Tear> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  @override
  void initState() {
    super.initState();
    _controller
      ..addStatusListener((status) {
        if (status.isCompleted) widget.onDone();
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    widget.image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _TearPainter(widget, _controller),
  );
}

class _TearPainter extends CustomPainter {
  _TearPainter(this.tear, this.progress) : super(repaint: progress);

  final _Tear tear;
  final Animation<double> progress;

  static const _tooth = 12.0;

  Path _half({required bool top}) {
    final Size(:width, :height) = tear.paper.size;
    final path = Path()..moveTo(0, tear.tearAt);
    var up = true;
    for (var x = _tooth; x < width + _tooth; x += _tooth) {
      path.lineTo(math.min(x, width), tear.tearAt + (up ? -5 : 5));
      up = !up;
    }
    final edge = top ? 0.0 : height;
    return path
      ..lineTo(width, edge)
      ..lineTo(0, edge)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final paper = tear.paper;
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, 1 - Curves.easeIn.transform(t));
    void half({
      required bool top,
      required Offset move,
      required double angle,
    }) {
      canvas
        ..save()
        ..translate(paper.left + move.dx, paper.top + move.dy)
        ..translate(paper.width / 2, tear.tearAt)
        ..rotate(angle)
        ..translate(-paper.width / 2, -tear.tearAt)
        ..clipPath(_half(top: top))
        ..drawImageRect(
          tear.image,
          Offset.zero &
              Size(tear.image.width.toDouble(), tear.image.height.toDouble()),
          Offset.zero & paper.size,
          paint,
        )
        ..restore();
    }

    canvas.clipRect(tear.clip);
    final out = Curves.easeOut.transform(t);
    half(top: true, move: Offset(-24 * out, -20 * out), angle: -0.05 * out);
    half(top: false, move: Offset(24 * out, 220 * t * t), angle: 0.08 * out);
  }

  @override
  bool shouldRepaint(_TearPainter old) => old.tear != tear;
}
