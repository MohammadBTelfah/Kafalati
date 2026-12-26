import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/features/auth/domain/country.dart';

void main() {
  final jordan = countries.firstWhere((c) => c.code == 'JO');
  final kuwait = countries.firstWhere((c) => c.code == 'KW');

  test('every way of writing a number gives the same result', () {
    for (final input in [
      '0790000000',
      '790000000',
      '079 000 0000',
      '079-000-0000',
      '٠٧٩٠٠٠٠٠٠٠',
      '۰۷۹۰۰۰۰۰۰۰',
      '+962790000000',
      '00962 79 000 0000',
      '\u2066+962 790000000\u2069',
    ]) {
      expect(normalizePhone(input, jordan), '+962790000000', reason: input);
    }
  });

  test(
    'the country decides the length, unless the number is international',
    () {
      expect(normalizePhone('50000000', kuwait), '+96550000000');
      expect(normalizePhone('0790000000', kuwait), isNull);
      expect(normalizePhone('+4915100000000', kuwait), '+4915100000000');
    },
  );

  test('rejects what cannot be a phone number', () {
    for (final input in [
      '',
      '079',
      'abcdefghi',
      '+',
      '+0123456789',
      '07900x0000',
    ]) {
      expect(normalizePhone(input, jordan), isNull, reason: input);
    }
  });
}
