import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/header_scaffold.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import 'login_form.dart';
import 'register_form.dart';

enum AuthMode { login, register }

/// Login and registration: a receipt coming out of the header.
class AuthScreen extends StatelessWidget {
  const AuthScreen({required this.mode, super.key});

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    final header = context.colors.header;
    return HeaderScaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            ColoredBox(
              color: header,
              child: const SafeArea(bottom: false, child: _Brand()),
            ),
            Stack(
              children: [
                // The header continues behind the top of the paper.
                Container(height: 96, color: header),
                SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        child: ReceiptPaper(
                          builder: (_) => switch (mode) {
                            AuthMode.login => const LoginForm(),
                            AuthMode.register => const RegisterForm(),
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onHeader = context.colors.onHeader;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: l10n.back,
                color: onHeader,
                // Mirrors itself in Arabic.
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              const LanguageButton(),
            ],
          ),
          const BrandMark(size: 72),
          Text(
            l10n.appName,
            style: Theme.of(context).textTheme.headlineSmall!
                .copyWith(color: onHeader),
          ),
        ],
      ),
    );
  }
}
