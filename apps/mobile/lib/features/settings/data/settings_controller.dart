import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/storage/secure_storage.dart';
import '../../reminders/domain/reminder.dart';

/// Choices that belong to this phone, not to the account.
class Settings {
  const Settings({
    this.theme = ThemeMode.system,
    this.reminderDays = defaultReminderDays,
    this.lock = false,
  });

  /// Unknown or damaged values become the default.
  factory Settings.fromJson(Map<String, dynamic> json) => Settings(
    theme: ThemeMode.values.asNameMap()[json['theme']] ?? ThemeMode.system,
    reminderDays: switch (json['reminderDays']) {
      final List<dynamic> saved => [
        for (final days in reminderOptions)
          if (saved.contains(days)) days,
      ],
      _ => defaultReminderDays,
    },
    lock: json['lock'] == true,
  );

  final ThemeMode theme;

  /// Days before the end of a warranty, most first. Empty means no reminders.
  final List<int> reminderDays;

  /// Opening the app needs a fingerprint, a face or the phone's code.
  final bool lock;

  Settings copyWith({ThemeMode? theme, List<int>? reminderDays, bool? lock}) =>
      Settings(
        theme: theme ?? this.theme,
        reminderDays: reminderDays ?? this.reminderDays,
        lock: lock ?? this.lock,
      );

  Map<String, Object> toJson() => {
    'theme': theme.name,
    'reminderDays': reminderDays,
    'lock': lock,
  };
}

/// Kept in secure storage, so nobody can switch the lock off by editing a file.
class SettingsController extends AsyncNotifier<Settings> {
  static const _key = 'settings';

  @override
  Future<Settings> build() async {
    try {
      final json = await ref.watch(secureStorageProvider).read(key: _key);
      if (json == null) return const Settings();
      return Settings.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } on Object {
      return const Settings();
    }
  }

  Future<void> setTheme(ThemeMode theme) =>
      _save((settings) => settings.copyWith(theme: theme));

  Future<void> setLock({required bool on}) =>
      _save((settings) => settings.copyWith(lock: on));

  Future<void> setReminder(int days, {required bool on}) => _save(
    (settings) => settings.copyWith(
      reminderDays: [
        for (final option in reminderOptions)
          if (option == days ? on : settings.reminderDays.contains(option))
            option,
      ],
    ),
  );

  Future<void> _save(Settings Function(Settings) change) async {
    final settings = change(await future);
    state = AsyncData(settings);
    await ref
        .read(secureStorageProvider)
        .write(key: _key, value: jsonEncode(settings.toJson()));
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsController, Settings>(
  SettingsController.new,
);
