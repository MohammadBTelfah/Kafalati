import '../../../core/text/digits.dart';

class Currency {
  const Currency(this.code, this.decimals, this.arabicSymbol);

  final String code;
  final int decimals;
  final String arabicSymbol;
}

const currencies = [
  Currency('JOD', 3, 'د.أ'),
  Currency('AED', 2, 'د.إ'),
  Currency('BHD', 3, 'د.ب'),
  Currency('DZD', 2, 'د.ج'),
  Currency('EGP', 2, 'ج.م'),
  Currency('EUR', 2, 'يورو'),
  Currency('ILS', 2, 'شيكل'),
  Currency('IQD', 3, 'د.ع'),
  Currency('KWD', 3, 'د.ك'),
  Currency('LBP', 2, 'ل.ل'),
  Currency('LYD', 3, 'د.ل'),
  Currency('MAD', 2, 'د.م'),
  Currency('OMR', 3, 'ر.ع'),
  Currency('QAR', 2, 'ر.ق'),
  Currency('SAR', 2, 'ر.س'),
  Currency('SDG', 2, 'ج.س'),
  Currency('SYP', 2, 'ل.س'),
  Currency('TND', 3, 'د.ت'),
  Currency('USD', 2, 'دولار'),
  Currency('YER', 2, 'ر.ي'),
];

/// A product from the server may use a currency that is not in the list above.
Currency currencyOf(String code) => currencies.firstWhere(
  (currency) => currency.code == code,
  orElse: () => Currency(code, 2, code),
);

/// The API's limit.
const _maxPrice = 1000000000000;

final _amount = RegExp(r'^(\d{1,12})(?:\.(\d*))?$');

/// Reads what people type, such as "1,250.5" or "١٢٫٥", without ever using a double.
/// Returns null when it is not an amount in this currency.
int? parsePrice(String input, Currency currency) {
  final value = westernDigits(input.trim())
      .replaceAll('٫', '.')
      .replaceAll(RegExp(r'[٬\s]'), '')
      // A comma before exactly three digits groups thousands. Otherwise it is a decimal point.
      .replaceAll(RegExp(r',(?=\d{3}(\D|$))'), '')
      .replaceAll(',', '.');
  final match = _amount.firstMatch(value);
  if (match == null) return null;
  final fraction = match[2] ?? '';
  if (fraction.length > currency.decimals) return null;
  final minor = int.parse(
    '${match[1]}${fraction.padRight(currency.decimals, '0')}',
  );
  return minor <= _maxPrice ? minor : null;
}

/// 12500 fils as "12.500", with commas between thousands when [grouped].
String formatAmount(int minor, Currency currency, {bool grouped = true}) {
  final digits = '$minor'.padLeft(currency.decimals + 1, '0');
  final split = digits.length - currency.decimals;
  final whole = digits.substring(0, split);
  final text = grouped
      ? whole.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',')
      : whole;
  return '$text.${digits.substring(split)}';
}
