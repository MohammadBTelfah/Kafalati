import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/text/search_text.dart';
import 'package:kafalati/features/products/domain/money.dart';

void main() {
  final jod = currencyOf('JOD');
  final usd = currencyOf('USD');

  test('reads prices the way people type them', () {
    expect(parsePrice('12.5', jod), 12500);
    expect(parsePrice('١٢٫٥٠٠', jod), 12500);
    expect(parsePrice('12,5', jod), 12500);
    expect(parsePrice('1,250', jod), 1250000);
    expect(parsePrice('1,250.75', usd), 125075);
    expect(parsePrice('١٬٢٥٠', usd), 125000);
    expect(parsePrice('0.29', usd), 29);
  });

  test('rejects what is not an amount in the currency', () {
    for (final value in ['', 'abc', '-5', '1.2.3', '12.345', '9999999999999']) {
      expect(parsePrice(value, usd), isNull, reason: value);
    }
  });

  test('prints every decimal of the currency', () {
    expect(formatAmount(12500, jod), '12.500');
    expect(formatAmount(5, usd), '0.05');
    expect(formatAmount(123456789, usd), '1,234,567.89');
    expect(formatAmount(123456789, usd, grouped: false), '1234567.89');
  });

  test('search ignores Arabic spelling differences', () {
    expect(searchText('ثلّاجة'), searchText('ثلاجه'));
    expect(searchText('أيفون ١٥'), searchText('ايفون 15'));
    expect(searchText('SONY'), 'sony');
  });
}
