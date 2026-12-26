import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/product.dart';

extension StatusDisplay on WarrantyStatus {
  String label(AppLocalizations l10n) => switch (this) {
    WarrantyStatus.valid => l10n.statusValid,
    WarrantyStatus.soon => l10n.statusSoon,
    WarrantyStatus.expired => l10n.statusExpired,
  };

  IconData get icon => switch (this) {
    WarrantyStatus.valid => Icons.check_circle_outline,
    WarrantyStatus.soon => Icons.schedule,
    WarrantyStatus.expired => Icons.event_busy_outlined,
  };

  Color text(AppColors colors) => switch (this) {
    WarrantyStatus.valid => colors.validText,
    WarrantyStatus.soon => colors.soonText,
    WarrantyStatus.expired => colors.expiredText,
  };

  Color background(AppColors colors) => switch (this) {
    WarrantyStatus.valid => colors.validBackground,
    WarrantyStatus.soon => colors.soonBackground,
    WarrantyStatus.expired => colors.expiredBackground,
  };
}

/// The last week of a warranty, when there is little time to use it.
bool lastWeek(Product product, CalendarDate today) =>
    product.daysLeft(today) >= 0 && product.daysLeft(today) <= 7;

/// Green, then orange for the last 30 days, then red for the last week and after the end.
Color warrantyColor(Product product, CalendarDate today, AppColors colors) =>
    lastWeek(product, today)
    ? colors.expiredText
    : product.status(today).text(colors);

/// The status in words with an icon, never by color alone.
class StatusLabel extends StatelessWidget {
  const StatusLabel(this.status, {this.urgent = false, super.key});

  final WarrantyStatus status;

  /// Red although the warranty has not ended yet.
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final look = urgent ? WarrantyStatus.expired : status;
    final color = look.text(context.colors);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: look.background(context.colors),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status.label(AppLocalizations.of(context)),
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
