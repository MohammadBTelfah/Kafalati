import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/text/search_text.dart';
import '../../../core/time/calendar_date.dart';

part 'product.freezed.dart';

/// The same list as the API, which knows them by [key].
enum ProductCategory {
  phones('phones'),
  computers('computers'),
  tvAudio('tv_audio'),
  homeAppliances('home_appliances'),
  kitchen('kitchen'),
  tools('tools'),
  other('other');

  const ProductCategory(this.key);

  /// A category from a newer version of the API becomes [other].
  static ProductCategory fromKey(String key) =>
      values.firstWhere((category) => category.key == key, orElse: () => other);

  final String key;
}

enum WarrantyStatus {
  valid,
  soon,
  expired;

  /// The last day still counts as covered.
  static WarrantyStatus fromDaysLeft(int days) => switch (days) {
    < 0 => expired,
    <= 30 => soon,
    _ => valid,
  };
}

@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required ProductCategory category,
    required CalendarDate purchaseDate,
    required int warrantyMonths,
    required String currency,
    required DateTime createdAt,
    String? store,

    /// In the smallest unit of the currency, because fractions of money must be exact.
    int? price,
    String? serialNumber,
    String? notes,

    /// The name of the image file on this phone.
    String? receiptImage,

    /// The image is in the account, but not on this phone yet.
    @Default(false) bool receiptWaiting,
  }) = _Product;

  const Product._();

  /// The last day of the warranty.
  CalendarDate get warrantyEnd => purchaseDate.addMonths(warrantyMonths);

  int daysLeft(CalendarDate today) => today.daysUntil(warrantyEnd);

  WarrantyStatus status(CalendarDate today) =>
      WarrantyStatus.fromDaysLeft(daysLeft(today));

  /// [query] must already be normalized with [searchText].
  bool matches(String query) => [
    name,
    store,
    serialNumber,
  ].nonNulls.any((field) => searchText(field).contains(query));
}
