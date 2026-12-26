import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/widgets/error_notice.dart';
import '../../core/widgets/receipt_paper.dart';
import '../../l10n/app_localizations.dart';
import '../auth/domain/country.dart';
import '../auth/presentation/auth_controller.dart';
import '../auth/presentation/auth_fields.dart';
import '../auth/presentation/auth_validators.dart';

/// A page with one form about the account. It saves to the server, so it needs a connection.
class _AccountForm extends StatefulWidget {
  const _AccountForm({
    required this.title,
    required this.saved,
    required this.onSave,
    required this.fields,
  });

  final String title;

  /// The message after saving.
  final String saved;
  final Future<void> Function() onSave;
  final List<Widget> Function({
    required bool enabled,
    required VoidCallback submit,
  })
  fields;

  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  ApiException? _error;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSave();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is ApiException
            ? error
            : const ApiException(ApiException.unknown);
      });
      return;
    }
    TextInput.finishAutofillContext();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(widget.saved)));
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Panel(
                child: Form(
                  key: _form,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_error case final error?) ...[
                          ErrorNotice(apiErrorMessage(error, l10n)),
                          const SizedBox(height: 24),
                        ],
                        ...widget.fields(enabled: !_busy, submit: _submit),
                        const SizedBox(height: 28),
                        SubmitButton(
                          label: l10n.save,
                          busy: _busy,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _user = switch (ref.read(authControllerProvider).value) {
    SignedIn(:final user) => user,
    _ => null,
  };
  late final _name = TextEditingController(text: _user?.fullName);
  late final _phone = TextEditingController(text: _user?.phone);

  /// Numbers typed without a country belong to the same one as before.
  late final _country = countryOf(_user?.phone ?? '');

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _AccountForm(
      title: l10n.editProfile,
      saved: l10n.profileSaved,
      onSave: () => ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            fullName: _name.text.trim(),
            phone: normalizePhone(_phone.text, _country)!,
          ),
      fields: ({required enabled, required submit}) => [
        NameField(controller: _name, enabled: enabled),
        const SizedBox(height: 24),
        PhoneField(
          controller: _phone,
          enabled: enabled,
          validator: (value) => normalizePhone(value ?? '', _country) == null
              ? l10n.phoneInvalid
              : null,
        ),
      ],
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirmation = TextEditingController();
  final _nextFocus = FocusNode();
  final _confirmationFocus = FocusNode();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirmation.dispose();
    _nextFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _AccountForm(
      title: l10n.changePassword,
      saved: l10n.passwordChanged,
      onSave: () => ref
          .read(authControllerProvider.notifier)
          .changePassword(_current.text, _next.text),
      fields: ({required enabled, required submit}) => [
        Text(
          l10n.changePasswordBody,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 28),
        PasswordField(
          controller: _current,
          enabled: enabled,
          label: l10n.currentPasswordLabel,
          autofillHint: AutofillHints.password,
          next: _nextFocus,
          validator: (value) => validateExistingPassword(value, l10n),
        ),
        const SizedBox(height: 24),
        PasswordField(
          controller: _next,
          focusNode: _nextFocus,
          enabled: enabled,
          label: l10n.newPasswordLabel,
          helper: l10n.passwordHint,
          autofillHint: AutofillHints.newPassword,
          next: _confirmationFocus,
          validator: (value) => value == _current.text && value!.isNotEmpty
              ? l10n.passwordUnchanged
              : validateNewPassword(value, l10n),
        ),
        const SizedBox(height: 24),
        PasswordField(
          controller: _confirmation,
          focusNode: _confirmationFocus,
          enabled: enabled,
          label: l10n.confirmPasswordLabel,
          autofillHint: AutofillHints.newPassword,
          validator: (value) =>
              value == _next.text ? null : l10n.passwordsDiffer,
          onSubmitted: submit,
        ),
      ],
    );
  }
}
