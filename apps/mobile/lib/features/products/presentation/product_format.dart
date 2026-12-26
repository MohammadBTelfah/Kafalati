import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/text/digits.dart';
import '../../../core/time/calendar_date.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/money.dart';
import '../domain/product.dart';

/// "31 يناير 2027". Always with 0-9, like the dates printed on receipts.
String formatDate(CalendarDate date, AppLocalizations l10n) {
  final month = DateFormat.MMMM(l10n.localeName)
      .format(DateTime(date.year, date.month));
  return '${date.day} $month ${date.year}';
}

String formatPrice(int price, String currencyCode, AppLocalizations l10n) {
  final currency = currencyOf(currencyCode);
  final unit = l10n.localeName == 'ar' ? currency.arabicSymbol : currency.code;
  return '${isolate(formatAmount(price, currency))} ${isolate(unit)}';
}

/// Days when it is close, months when it is far.
String timeLeft(Product product, CalendarDate today, AppLocalizations l10n) {
  final end = product.warrantyEnd;
  final days = product.daysLeft(today);
  if (days >= 0) {
    return days < 90
        ? l10n.daysLeft(days)
        : l10n.monthsLeft(today.monthsUntil(end));
  }
  return days > -90
      ? l10n.endedDaysAgo(-days)
      : l10n.endedMonthsAgo(end.monthsUntil(today));
}

/// The share of the warranty that is left, from 0 to 1.
double warrantyShare(Product product, CalendarDate today) =>
    (product.daysLeft(today) /
            product.purchaseDate.daysUntil(product.warrantyEnd))
        .clamp(0, 1);

String warrantyLength(int months, AppLocalizations l10n) => months % 12 == 0
    ? l10n.warrantyYears(months ~/ 12)
    : l10n.warrantyMonths(months);

extension CategoryDisplay on ProductCategory {
  String label(AppLocalizations l10n) => switch (this) {
    ProductCategory.phones => l10n.categoryPhones,
    ProductCategory.computers => l10n.categoryComputers,
    ProductCategory.tvAudio => l10n.categoryTvAudio,
    ProductCategory.homeAppliances => l10n.categoryHomeAppliances,
    ProductCategory.kitchen => l10n.categoryKitchen,
    ProductCategory.tools => l10n.categoryTools,
    ProductCategory.other => l10n.categoryOther,
  };

  IconData get icon => switch (this) {
    ProductCategory.phones => Icons.smartphone,
    ProductCategory.computers => Icons.laptop,
    ProductCategory.tvAudio => Icons.tv,
    ProductCategory.homeAppliances => Icons.local_laundry_service_outlined,
    ProductCategory.kitchen => Icons.kitchen,
    ProductCategory.tools => Icons.handyman_outlined,
    ProductCategory.other => Icons.inventory_2_outlined,
  };
}
