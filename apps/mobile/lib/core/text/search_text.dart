import 'digits.dart';

final _marks = RegExp('[\u064b-\u065f\u0670\u0640]');
final _alef = RegExp('[أإآٱ]');

/// Makes different spellings of the same Arabic word equal, so search finds them all.
String searchText(String value) =>
    westernDigits(value)
        .toLowerCase()
        .replaceAll(_marks, '')
        .replaceAll(_alef, 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .trim();
