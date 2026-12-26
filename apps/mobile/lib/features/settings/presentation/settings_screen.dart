import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/action_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../../lock/data/authenticator.dart';
import '../../products/data/product_providers.dart';
import '../../reminders/domain/reminder.dart';
import '../../reminders/presentation/reminder_controller.dart';
import '../../reminders/presentation/reminders_off_notice.dart';
import '../../shell/presentation/app_shell.dart';
import '../data/product_export.dart';
import '../data/settings_controller.dart';
import 'theme_choice.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    final controller = ref.read(settingsProvider.notifier);
    final locale = ref.watch(localeProvider).value ?? arabic;
    return Scaffold(
      appBar: AppBar(leading: const MenuButton(), title: Text(l10n.settings)),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: pagePadding(context),
              children: [
                PaperSection(
                  title: l10n.languageTitle,
                  children: [
                    _Choices(
                      options: {arabic: 'العربية', english: 'English'},
                      selected: locale,
                      onSelected: ref.read(localeProvider.notifier).set,
                    ),
                  ],
                ),
                PaperSection(
                  title: l10n.themeTitle,
                  children: [
                    ThemeChoice(
                      selected: settings.theme,
                      onSelected: controller.setTheme,
                    ),
                  ],
                ),
                PaperSection(
                  title: l10n.reminderTimesTitle,
                  body: settings.reminderDays.isEmpty
                      ? l10n.reminderTimesNone
                      : l10n.reminderTimesBody,
                  children: [
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final days in reminderOptions)
                          FilterChip(
                            label: Text(l10n.daysBefore(days)),
                            selected: settings.reminderDays.contains(days),
                            onSelected: (on) =>
                                controller.setReminder(days, on: on),
                          ),
                      ],
                    ),
                    if (settings.reminderDays.isNotEmpty &&
                        ref.watch(reminderControllerProvider) == false) ...[
                      const SizedBox(height: 12),
                      const RemindersOffNotice(),
                    ],
                  ],
                ),
                PaperSection(
                  title: l10n.lockSettingTitle,
                  body: l10n.lockSettingBody,
                  children: [_LockSwitch(on: settings.lock)],
                ),
                PaperSection(
                  title: l10n.exportTitle,
                  body: l10n.exportBody,
                  children: const [_ExportButton()],
                ),
              ],
            ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final MapEntry(:key, :value) in options.entries)
        ChoiceChip(
          label: Text(value),
          selected: key == selected,
          onSelected: (_) => onSelected(key),
        ),
    ],
  );
}

class _LockSwitch extends ConsumerStatefulWidget {
  const _LockSwitch({required this.on});

  final bool on;

  @override
  ConsumerState<_LockSwitch> createState() => _LockSwitchState();
}

class _LockSwitchState extends ConsumerState<_LockSwitch> {
  bool _asking = false;

  /// Asks in both directions: the owner must be able to open the lock, and someone who found
  /// the phone unlocked must not be able to remove it.
  Future<void> _set(bool on) async {
    if (_asking) return;
    _asking = true;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final settings = ref.read(settingsProvider.notifier);
    final result = await ref.read(authenticatorProvider).authenticate(l10n);
    _asking = false;
    final message = switch (result) {
      AuthResult.unavailable => l10n.lockUnavailable,
      AuthResult.failed => l10n.lockFailed,
      _ => null,
    };
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    if (result == AuthResult.success) await settings.setLock(on: on);
  }

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        AppLocalizations.of(context).lockSwitch,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      value: widget.on,
      onChanged: _set,
    ),
  );
}

class _ExportButton extends ConsumerWidget {
  const _ExportButton();

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final products = ref.read(productsProvider).value ?? const [];
    void say(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (products.isEmpty) return say(l10n.exportEmpty);

    // Large tablets show the list of apps next to the button.
    final button = context.findRenderObject()! as RenderBox;
    final today = ref.read(todayProvider);
    try {
      await ref
          .read(fileSharerProvider)
          .share(
            'kafalati-$today.csv',
            productsCsv(products, today, l10n),
            button.localToGlobal(Offset.zero) & button.size,
          );
    } on Exception catch (error) {
      debugPrint('Export failed: ${error.runtimeType}');
      say(l10n.exportFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => OutlinedButton.icon(
    onPressed: () => _export(context, ref),
    icon: const Icon(Icons.ios_share),
    label: Text(AppLocalizations.of(context).exportAction),
  );
}
