import 'package:kafalati/core/time/calendar_date.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:uuid/uuid.dart';

/// A product whose one-month warranty ends exactly [days] after [now].
Product endingIn(
  int days,
  DateTime now, {
  String name = 'ثلاجة',
  String? store,
  String? serialNumber,
}) {
  final end = CalendarDate.fromDateTime(now).addDays(days);
  // The last days of a month are not always reached by adding a month, so go back until it is.
  var months = 1;
  while (end.addMonths(-months).addMonths(months) != end) {
    months++;
  }
  return Product(
    id: const Uuid().v4(),
    name: name,
    category: ProductCategory.kitchen,
    purchaseDate: end.addMonths(-months),
    warrantyMonths: months,
    currency: 'JOD',
    createdAt: now,
    store: store,
    serialNumber: serialNumber,
  );
}
