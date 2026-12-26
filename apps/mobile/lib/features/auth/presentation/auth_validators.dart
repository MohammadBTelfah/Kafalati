import '../../../l10n/app_localizations.dart';

// The same limits as the API. The server still checks everything itself.
const minPasswordLength = 10;
const maxPasswordLength = 128;
const maxEmailLength = 254;
const maxNameLength = 80;

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]{2,}$');

String? validateEmail(String? value, AppLocalizations l10n) =>
    _email.hasMatch((value ?? '').trim()) ? null : l10n.emailInvalid;

final _fullName = RegExp(r"^[\p{L}\p{M}][\p{L}\p{M} .'’-]*$", unicode: true);

String? validateFullName(String? value, AppLocalizations l10n) {
  final name = (value ?? '').trim();
  return name.length >= 2 && _fullName.hasMatch(name)
      ? null
      : l10n.fullNameInvalid;
}

String? validateNewPassword(String? value, AppLocalizations l10n) =>
    (value ?? '').length >= minPasswordLength ? null : l10n.passwordTooShort;

/// Login does not repeat the length rule, so changing it never locks anyone out.
String? validateExistingPassword(String? value, AppLocalizations l10n) =>
    (value ?? '').isNotEmpty ? null : l10n.passwordRequired;
