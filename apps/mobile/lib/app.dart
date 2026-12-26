import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/lock/presentation/lock_gate.dart';
import 'features/reminders/presentation/reminder_controller.dart';
import 'features/settings/data/settings_controller.dart';
import 'l10n/app_localizations.dart';

class KafalatiApp extends ConsumerWidget {
  const KafalatiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the reminders up to date for as long as the app runs.
    ref.listen(reminderControllerProvider, (_, _) {});
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(settingsProvider.select((s) => s.value?.theme)),
      builder: (_, child) => LockGate(child: child!),
      locale: ref.watch(localeProvider).value ?? arabic,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
