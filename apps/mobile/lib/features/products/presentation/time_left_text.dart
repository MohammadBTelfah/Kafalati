import 'package:material_ui/material_ui.dart';

import '../../../core/time/calendar_date.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product.dart';
import 'product_format.dart';

/// "12 days left" with the number large enough to read across a room.
class TimeLeftText extends StatelessWidget {
  const TimeLeftText({
    required this.product,
    required this.today,
    required this.color,
    super.key,
  });

  final Product product;
  final CalendarDate today;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final phrase = timeLeft(product, today, AppLocalizations.of(context));
    final number = RegExp(r'\d+').firstMatch(phrase);
    // Some lengths are words only, such as "two days".
    if (number == null) {
      return Text(phrase, style: text.displaySmall!.copyWith(color: color));
    }
    return Text.rich(
      TextSpan(
        style: text.titleMedium!.copyWith(color: color),
        children: [
          TextSpan(text: phrase.substring(0, number.start)),
          TextSpan(
            text: number[0],
            style: const TextStyle(
              fontSize: 64,
              height: 1.1,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          TextSpan(text: phrase.substring(number.end)),
        ],
      ),
    );
  }
}

/// How much of the warranty is left. The words next to it say the same.
class WarrantyBar extends StatelessWidget {
  const WarrantyBar({required this.left, required this.color, super.key});

  /// From 0 to 1.
  final double left;
  final Color color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: ColoredBox(
      // A little of the color stays visible when almost nothing is left.
      color: Color.lerp(Theme.of(context).colorScheme.outline, color, 0.3)!,
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: left,
        child: SizedBox(height: 4, child: ColoredBox(color: color)),
      ),
    ),
  );
}
