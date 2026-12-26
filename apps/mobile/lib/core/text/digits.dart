/// Arabic-Indic and Persian digits as 0-9.
String westernDigits(String value) => value.replaceAllMapped(
  RegExp('[٠-٩۰-۹]'),
  (match) => '${match[0]!.codeUnitAt(0) & 0xF}',
);

/// Keeps text such as numbers and codes in order inside an Arabic sentence.
String isolate(String value) => '\u2068$value\u2069';
