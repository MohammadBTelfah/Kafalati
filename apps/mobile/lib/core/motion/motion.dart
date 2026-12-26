import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The user has asked the phone for less motion.
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Fades in while moving up a little. Neighbours with a higher [index] follow a moment later.
/// Taps work from the first frame.
class Entrance extends StatefulWidget {
  const Entrance({
    required this.index,
    required this.child,
    this.play = true,
    super.key,
  });

  final int index;

  /// Read once, when the widget appears.
  final bool play;
  final Widget child;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  static const _step = 40;
  static const _move = 250;

  /// Later ones come together, so nobody waits for the end of a long list.
  late final int _delay = math.min(widget.index, 8) * _step;
  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _move),
  );
  late final _shown = CurvedAnimation(
    parent: _controller,
    curve: Interval(_delay / (_delay + _move), 1, curve: Curves.easeOutCubic),
  );
  late final _offset = Tween(
    begin: const Offset(0, 0.15),
    end: Offset.zero,
  ).animate(_shown);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.play && !reduceMotion(context)) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _shown,
    // Screen readers find everything at once.
    alwaysIncludeSemantics: true,
    child: SlideTransition(position: _offset, child: widget.child),
  );
}

/// Shrinks a little under the finger. It only watches, so the button inside works as usual.
class PressScale extends StatefulWidget {
  const PressScale({required this.child, this.scale = 0.97, super.key});

  final double scale;
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    onPointerUp: (_) => _set(false),
    onPointerCancel: (_) => _set(false),
    child: AnimatedScale(
      scale: _pressed && !reduceMotion(context) ? widget.scale : 1,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Uncovers a receipt from top to bottom, like paper coming out of a printer. Nothing is
/// clipped or moved, so the fields can be used at once.
class Printing extends StatefulWidget {
  const Printing({required this.paper, required this.child, super.key});

  /// The color of the paper that is still empty.
  final Color paper;
  final Widget child;

  @override
  State<Printing> createState() => _PrintingState();
}

class _PrintingState extends State<Printing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) {
      reduceMotion(context) ? _controller.value = 1 : _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _EmptyPaper(
      _controller,
      widget.paper,
      // The part below the screen does not need its share of the time.
      MediaQuery.sizeOf(context).height,
    ),
    child: widget.child,
  );
}

class _EmptyPaper extends CustomPainter {
  _EmptyPaper(this.printed, this.color, this.screen) : super(repaint: printed);

  final Animation<double> printed;
  final Color color;
  final double screen;

  @override
  void paint(Canvas canvas, Size size) {
    if (printed.isCompleted) return;
    canvas.drawRect(
      Rect.fromLTRB(0, printed.value * screen, size.width, size.height),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_EmptyPaper old) =>
      old.color != color || old.screen != screen;
}
