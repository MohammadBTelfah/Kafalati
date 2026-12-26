import '../../../core/time/calendar_date.dart';
import '../../products/domain/product.dart';

/// A value read from the receipt. When it is not [sure], the user is asked to check it.
class Scanned<T> {
  const Scanned(this.value, {required this.sure});

  final T value;
  final bool sure;
}

/// What the server read from a receipt. A field is null when it was not found.
class ScanResult {
  const ScanResult({
    required this.sample,
    this.name,
    this.category,
    this.store,
    this.price,
    this.currency,
    this.purchaseDate,
    this.warrantyMonths,
    this.serialNumber,
  });

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] as Map<String, dynamic>;
    Scanned<T>? read<T, J>(String key, T Function(J value) convert) =>
        switch (fields[key]) {
          {'value': final J value, 'confidence': final num confidence} =>
            Scanned(convert(value), sure: confidence >= _sure),
          _ => null,
        };
    String text(String value) => value;
    int number(int value) => value;
    return ScanResult(
      sample: json['sample'] as bool,
      name: read('name', text),
      category: read(
        'category',
        (String key) => ProductCategory.values.firstWhere(
          (category) => category.key == key,
          orElse: () => ProductCategory.other,
        ),
      ),
      store: read('store', text),
      price: read('price', number),
      currency: read('currency', text),
      purchaseDate: read('purchaseDate', CalendarDate.parse),
      warrantyMonths: read('warrantyMonths', number),
      serialNumber: read('serialNumber', text),
    );
  }

  /// The server gives less than this to everything without a clear label on the receipt, and
  /// to dates where the day and the month could be swapped.
  static const _sure = 0.85;

  /// The server has no text reading set up and returned an example.
  final bool sample;
  final Scanned<String>? name;
  final Scanned<ProductCategory>? category;
  final Scanned<String>? store;

  /// In the smallest unit of [currency], or of JOD when that is null.
  final Scanned<int>? price;
  final Scanned<String>? currency;
  final Scanned<CalendarDate>? purchaseDate;
  final Scanned<int>? warrantyMonths;
  final Scanned<String>? serialNumber;

  bool get isEmpty => [
    name,
    store,
    price,
    purchaseDate,
    warrantyMonths,
    serialNumber,
  ].nonNulls.isEmpty;
}
