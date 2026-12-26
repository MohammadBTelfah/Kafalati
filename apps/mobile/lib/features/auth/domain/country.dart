import '../../../core/text/digits.dart';

/// A country with its phone rules: dial code and digits after it, without the leading zero.
class Country {
  const Country(
    this.code,
    this.dialCode,
    this.arabicName,
    this.englishName,
    this.minDigits, [
    int? maxDigits,
  ]) : maxDigits = maxDigits ?? minDigits;

  final String code;
  final String dialCode;
  final String arabicName;
  final String englishName;
  final int minDigits;
  final int maxDigits;
}

/// Numbers from other countries can be typed in full, starting with + or 00.
const countries = [
  Country('JO', '962', 'الأردن', 'Jordan', 8, 9),
  Country('AE', '971', 'الإمارات', 'United Arab Emirates', 8, 9),
  Country('BH', '973', 'البحرين', 'Bahrain', 8),
  Country('DZ', '213', 'الجزائر', 'Algeria', 8, 9),
  Country('SA', '966', 'السعودية', 'Saudi Arabia', 9),
  Country('SD', '249', 'السودان', 'Sudan', 9),
  Country('SO', '252', 'الصومال', 'Somalia', 7, 9),
  Country('IQ', '964', 'العراق', 'Iraq', 8, 10),
  Country('KW', '965', 'الكويت', 'Kuwait', 8),
  Country('MA', '212', 'المغرب', 'Morocco', 9),
  Country('YE', '967', 'اليمن', 'Yemen', 7, 9),
  Country('TN', '216', 'تونس', 'Tunisia', 8),
  Country('KM', '269', 'جزر القمر', 'Comoros', 7),
  Country('DJ', '253', 'جيبوتي', 'Djibouti', 8),
  Country('SY', '963', 'سوريا', 'Syria', 8, 9),
  Country('OM', '968', 'عُمان', 'Oman', 8),
  Country('PS', '970', 'فلسطين', 'Palestine', 8, 9),
  Country('QA', '974', 'قطر', 'Qatar', 8),
  Country('LB', '961', 'لبنان', 'Lebanon', 7, 8),
  Country('LY', '218', 'ليبيا', 'Libya', 8, 9),
  Country('EG', '20', 'مصر', 'Egypt', 8, 10),
  Country('MR', '222', 'موريتانيا', 'Mauritania', 8),
];

/// The country of a number in the international form.
Country countryOf(String phone) => countries.firstWhere(
  (country) => phone.startsWith('+${country.dialCode}'),
  orElse: () => countries.first,
);

final _separators = RegExp(r'[\s\-().\u200e\u200f\u2066-\u2069]');
final _international = RegExp(r'^[1-9]\d{7,14}$');
final _digits = RegExp(r'^\d+$');

/// The number in the international form the API stores, or null when it cannot be right.
String? normalizePhone(String input, Country country) {
  final value = westernDigits(input).replaceAll(_separators, '');
  final full = value.startsWith('+')
      ? value.substring(1)
      : value.startsWith('00')
      ? value.substring(2)
      : null;
  if (full != null) return _international.hasMatch(full) ? '+$full' : null;

  final national = value.replaceFirst(RegExp('^0'), '');
  final valid =
      _digits.hasMatch(national) &&
      national.length >= country.minDigits &&
      national.length <= country.maxDigits;
  return valid ? '+${country.dialCode}$national' : null;
}
