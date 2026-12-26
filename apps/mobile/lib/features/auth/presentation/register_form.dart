import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/error_notice.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/country.dart';
import '../domain/session.dart';
import 'auth_controller.dart';
import 'auth_fields.dart';
import 'auth_validators.dart';
import 'photo_sheet.dart';
import 'user_avatar.dart';

class RegisterForm extends ConsumerStatefulWidget {
  const RegisterForm({super.key});

  @override
  ConsumerState<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends ConsumerState<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _errorKey = GlobalKey();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _phoneFocus = FocusNode();
  final _confirmationFocus = FocusNode();
  Country _country = countries.first;
  Uint8List? _photo;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _phoneFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  Future<void> _choosePhoto() async {
    final choice = await showPhotoSheet(
      context,
      ref,
      canRemove: _photo != null,
    );
    if (choice == null || !mounted) return;
    setState(() => _photo = choice.photo);
  }

  Future<void> _submit() async {
    if (_busy) return;
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // The form is longer than the screen, so show the first field to fix.
      await Scrollable.ensureVisible(invalid.first.context, alignment: 0.2);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .register(
            Registration(
              fullName: _name.text.trim(),
              phone: normalizePhone(_phone.text, _country)!,
              email: _email.text.trim(),
              password: _password.text,
            ),
            photo: _photo,
          );
      TextInput.finishAutofillContext();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is ApiException
            ? error
            : const ApiException(ApiException.unknown);
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final notice = _errorKey.currentContext;
        if (notice != null) Scrollable.ensureVisible(notice, alignment: 0.2);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context) == arabic;
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormHeading(l10n.registerTitle),
            if (_error case final error?) ...[
              ErrorNotice(apiErrorMessage(error, l10n), key: _errorKey),
              const SizedBox(height: 24),
            ],
            _PhotoField(photo: _photo, onPressed: _busy ? null : _choosePhoto),
            const SizedBox(height: 28),
            NameField(
              controller: _name,
              enabled: !_busy,
              // The country is already chosen, so the keyboard skips it.
              next: _phoneFocus,
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<Country>(
              initialValue: _country,
              isExpanded: true,
              itemHeight: null,
              menuMaxHeight: 400,
              onChanged: _busy
                  ? null
                  : (country) => setState(() => _country = country!),
              decoration: InputDecoration(labelText: l10n.countryLabel),
              items: [
                for (final country in countries)
                  DropdownMenuItem(
                    value: country,
                    // The isolate keeps the plus sign in front of the number in Arabic.
                    child: Text(
                      '${isArabic ? country.arabicName : country.englishName} '
                      '\u2066+${country.dialCode}\u2069',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            PhoneField(
              controller: _phone,
              focusNode: _phoneFocus,
              enabled: !_busy,
              validator: (value) =>
                  normalizePhone(value ?? '', _country) == null
                  ? l10n.phoneInvalid
                  : null,
            ),
            const SizedBox(height: 24),
            EmailField(controller: _email, enabled: !_busy),
            const SizedBox(height: 24),
            PasswordField(
              controller: _password,
              enabled: !_busy,
              label: l10n.passwordLabel,
              helper: l10n.passwordHint,
              autofillHint: AutofillHints.newPassword,
              next: _confirmationFocus,
              validator: (value) => validateNewPassword(value, l10n),
            ),
            const SizedBox(height: 24),
            PasswordField(
              controller: _confirmation,
              focusNode: _confirmationFocus,
              enabled: !_busy,
              label: l10n.confirmPasswordLabel,
              autofillHint: AutofillHints.newPassword,
              validator: (value) =>
                  value == _password.text ? null : l10n.passwordsDiffer,
              onSubmitted: _submit,
            ),
            const SizedBox(height: 28),
            SubmitButton(
              label: l10n.registerAction,
              busy: _busy,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => context.go(Routes.login),
              child: Text(l10n.goToLogin, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoField extends StatelessWidget {
  const _PhotoField({required this.photo, required this.onPressed});

  final Uint8List? photo;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: InkWell(
          onTap: onPressed,
          child: Row(
            children: [
              Avatar(photo: photo, size: 80),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      photo == null ? l10n.photoAdd : l10n.photoChange,
                      style: text.titleMedium,
                    ),
                    Text(l10n.photoOptional, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
