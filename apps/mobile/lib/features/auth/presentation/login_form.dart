import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/error_notice.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_controller.dart';
import 'auth_fields.dart';
import 'auth_validators.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(_email.text.trim(), _password.text);
      // Lets the phone offer to save the password. The router then leaves this screen.
      TextInput.finishAutofillContext();
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error is ApiException
            ? error
            : const ApiException(ApiException.unknown);
      });
    }
  }

  String? _message(AppLocalizations l10n) {
    if (_error case final error?) return apiErrorMessage(error, l10n);
    final auth = ref.watch(authControllerProvider).value;
    final expired = auth is SignedOut && auth.expired;
    return expired && !_busy ? l10n.sessionExpired : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = _message(l10n);
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormHeading(l10n.loginTitle),
            if (message != null) ...[
              ErrorNotice(message),
              const SizedBox(height: 24),
            ],
            EmailField(controller: _email, enabled: !_busy),
            const SizedBox(height: 24),
            PasswordField(
              controller: _password,
              enabled: !_busy,
              label: l10n.passwordLabel,
              autofillHint: AutofillHints.password,
              validator: (value) => validateExistingPassword(value, l10n),
              onSubmitted: _submit,
            ),
            const SizedBox(height: 28),
            SubmitButton(
              label: l10n.loginAction,
              busy: _busy,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _busy ? null : () => context.go(Routes.register),
              child: Text(l10n.goToRegister, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
