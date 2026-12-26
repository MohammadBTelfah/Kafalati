import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/text/ltr_align.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_validators.dart';

String apiErrorMessage(ApiException error, AppLocalizations l10n) =>
    switch (error.code) {
      'INVALID_CREDENTIALS' => l10n.errorInvalidCredentials,
      'WRONG_PASSWORD' => l10n.errorWrongPassword,
      'EMAIL_TAKEN' => l10n.errorEmailTaken,
      'RATE_LIMITED' => l10n.errorRateLimited,
      'VALIDATION_ERROR' => l10n.errorCheckFields,
      'INVALID_PHOTO' ||
      'PAYLOAD_TOO_LARGE' ||
      'UNSUPPORTED_MEDIA_TYPE' => l10n.photoInvalid,
      'OCR_UNAVAILABLE' || 'STORAGE_UNAVAILABLE' => l10n.scanUnavailable,
      ApiException.offline => l10n.errorOffline,
      _ => l10n.errorUnknown,
    };

class FormHeading extends StatelessWidget {
  const FormHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      const SizedBox(height: 16),
      const PrintedLine(),
      const SizedBox(height: 28),
    ],
  );
}

class EmailField extends StatelessWidget {
  const EmailField({
    required this.controller,
    required this.enabled,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textDirection: TextDirection.ltr,
      textAlign: ltrAlign(context),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      inputFormatters: [LengthLimitingTextInputFormatter(maxEmailLength)],
      validator: (value) => validateEmail(value, l10n),
      decoration: InputDecoration(labelText: l10n.emailLabel),
    );
  }
}

class NameField extends StatelessWidget {
  const NameField({
    required this.controller,
    required this.enabled,
    this.next,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final FocusNode? next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textInputAction: TextInputAction.next,
      onEditingComplete: next?.requestFocus,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.name],
      inputFormatters: [LengthLimitingTextInputFormatter(maxNameLength)],
      validator: (value) => validateFullName(value, l10n),
      decoration: InputDecoration(labelText: l10n.fullNameLabel),
    );
  }
}

class PhoneField extends StatelessWidget {
  const PhoneField({
    required this.controller,
    required this.enabled,
    required this.validator,
    this.focusNode,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final FormFieldValidator<String> validator;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      textDirection: TextDirection.ltr,
      textAlign: ltrAlign(context),
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [LengthLimitingTextInputFormatter(24)],
      validator: validator,
      decoration: InputDecoration(
        labelText: l10n.phoneLabel,
        helperText: l10n.phoneHint,
        helperMaxLines: 3,
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.enabled,
    required this.label,
    required this.validator,
    required this.autofillHint,
    this.helper,
    this.focusNode,
    this.next,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final String label;
  final FormFieldValidator<String> validator;
  final String autofillHint;
  final String? helper;

  final FocusNode? focusNode;

  /// The field after this one. Without it the keyboard would go to the eye button.
  final FocusNode? next;

  /// Set on the last field of a form.
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSubmitted = widget.onSubmitted;
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      textDirection: TextDirection.ltr,
      textAlign: ltrAlign(context),
      obscureText: !_visible,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      autofillHints: [widget.autofillHint],
      inputFormatters: [LengthLimitingTextInputFormatter(maxPasswordLength)],
      validator: widget.validator,
      onEditingComplete: widget.next?.requestFocus,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        helperMaxLines: 2,
        suffixIcon: IconButton(
          tooltip: _visible ? l10n.hidePassword : l10n.showPassword,
          onPressed: () => setState(() => _visible = !_visible),
          icon: Icon(
            _visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ),
    );
  }
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    required this.label,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PressScale(
    child: FilledButton(
      onPressed: onPressed,
      child: busy
          ? SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: context.colors.onAccent,
              ),
            )
          : Text(label),
    ),
  );
}
