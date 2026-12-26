import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/header_scaffold.dart';
import '../../../core/widgets/language_button.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';

/// Explains the app before asking for an account.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => HeaderScaffold(
    body: Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Stack(
              children: [
                // The header continues behind the top of the paper.
                Positioned.fill(
                  bottom: null,
                  child: Container(height: 420, color: context.colors.header),
                ),
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [_Intro(), _HowItWorks()],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const _Actions(),
      ],
    ),
  );
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final onHeader = context.colors.onHeader;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const BrandMark(size: 48),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                l10n.appName,
                style: text.headlineSmall!.copyWith(color: onHeader),
              ),
            ),
            const LanguageButton(),
          ],
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            l10n.welcomeTitle,
            style: text.displaySmall!.copyWith(color: onHeader),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.welcomeBody,
          style: text.bodyLarge!.copyWith(color: onHeader),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}

/// The three steps, printed like the items of a receipt.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      (l10n.stepScanTitle, l10n.stepScanBody),
      (l10n.stepTrackTitle, l10n.stepTrackBody),
      (l10n.stepRemindTitle, l10n.stepRemindBody),
    ];
    return ReceiptPaper(
      builder: (_) => Column(
        children: [
          for (final (index, (title, body)) in steps.indexed) ...[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: PrintedLine(),
              ),
            _Step(number: index + 1, title: title, body: body),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$number',
            style: text.headlineSmall!.copyWith(color: context.colors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                const SizedBox(height: 2),
                Text(body, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.background,
        border: Border(top: BorderSide(color: context.colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                children: [
                  FilledButton(
                    onPressed: () => context.go(Routes.register),
                    child: Text(l10n.welcomeRegister),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => context.go(Routes.login),
                    child: Text(l10n.welcomeLogin),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
