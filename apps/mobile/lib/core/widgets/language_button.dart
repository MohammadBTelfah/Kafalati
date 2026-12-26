import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';
import '../theme/app_colors.dart';

/// Switches between Arabic and English. For the plum header.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    style: TextButton.styleFrom(foregroundColor: context.colors.onHeader),
    onPressed: ref.read(localeProvider.notifier).toggle,
    child: Text(AppLocalizations.of(context).switchLanguage),
  );
}
