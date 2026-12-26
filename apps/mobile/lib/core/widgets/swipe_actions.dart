import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';

class SwipeAction {
  const SwipeAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;
}

/// Swiping sideways, in either direction, uncovers the [actions] next to the [child]. So does a
/// long press, and screen readers offer them by name. Nothing happens until one is tapped.
class SwipeActions extends StatefulWidget {
  const SwipeActions({
    required this.actions,
    required this.child,
    this.swipe = true,
    super.key,
  });

  final List<SwipeAction> actions;
  final Widget child;

  /// False leaves sideways swipes to the parent, and only the long press remains.
  final bool swipe;

  @override
  State<SwipeActions> createState() => _SwipeActionsState();
}

class _SwipeActionsState extends State<SwipeActions>
    with SingleTickerProviderStateMixin {
  static const _buttonWidth = 80.0;

  double get _width => widget.actions.length * _buttonWidth;

  /// How far the child has moved to the right, or to the left if negative.
  late final _offset = AnimationController(
    vsync: this,
    value: 0,
    lowerBound: -_width,
    upperBound: _width,
  );

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _moveTo(double offset) {
    if (reduceMotion(context)) {
      _offset.value = offset;
      return;
    }
    _offset.animateTo(
      offset,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    );
  }

  void _close() {
    if (_offset.value != 0) _moveTo(0);
  }

  void _openAtEnd() => _moveTo(
    Directionality.of(context) == TextDirection.rtl ? _width : -_width,
  );

  void _release(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    final offset = _offset.value;
    final open = speed.abs() > 300
        // A quick swipe back closes it.
        ? speed.sign == offset.sign
        : offset.abs() > _width / 3;
    _moveTo(open ? _width * offset.sign : 0);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    customSemanticsActions: {
      for (final action in widget.actions)
        CustomSemanticsAction(label: action.label): action.onTap,
    },
    child: TapRegion(
      // Only one stays open, because the next touch is outside.
      onTapOutside: (_) => _close(),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onHorizontalDragUpdate: widget.swipe
            ? (details) => _offset.value += details.primaryDelta!
            : null,
        onHorizontalDragEnd: widget.swipe ? _release : null,
        onLongPress: _openAtEnd,
        child: AnimatedBuilder(
          animation: _offset,
          child: widget.child,
          builder: (_, child) {
            final offset = _offset.value;
            return Stack(
              children: [
                Transform.translate(
                  offset: Offset(offset, 0),
                  child: GestureDetector(
                    // While open, a tap on the child only closes it.
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: offset == 0 ? null : _close,
                    child: AbsorbPointer(absorbing: offset != 0, child: child),
                  ),
                ),
                if (offset != 0)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: offset > 0 ? 0 : null,
                    right: offset > 0 ? null : 0,
                    width: offset.abs(),
                    child: ClipRect(
                      child: OverflowBox(
                        minWidth: _width,
                        maxWidth: _width,
                        alignment: offset > 0
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final action in widget.actions)
                              Expanded(child: _button(action)),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _button(SwipeAction action) => Padding(
    padding: const EdgeInsets.all(4),
    child: Material(
      color: action.background,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _close();
          action.onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                Icon(action.icon, color: action.color),
                const SizedBox(height: 4),
                Text(
                  action.label,
                  style: Theme.of(context).textTheme.labelLarge!
                      .copyWith(color: action.color, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
