import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/time/today.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/data/product_providers.dart';
import '../../products/domain/product.dart';
import '../../settings/data/settings_controller.dart';
import '../data/notification_gateway.dart';
import '../domain/reminder.dart';

/// Null until the settings are read.
final reminderDaysProvider = Provider<List<int>?>(
  (ref) => ref.watch(settingsProvider.select((s) => s.value?.reminderDays)),
);

/// Set when a notification is tapped. The router opens the product and clears it.
class TappedReminder extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? productId) => state = productId;
}

final tappedReminderProvider = NotifierProvider<TappedReminder, String?>(
  TappedReminder.new,
);

/// Keeps the phone's scheduled notifications equal to what the products need.
///
/// The state says whether notifications are allowed. Null means not known yet.
class ReminderController extends Notifier<bool?> {
  NotificationGateway get _gateway => ref.read(notificationGatewayProvider);

  /// Calls to the phone run one after another, so an old plan can never overwrite a new one.
  Future<void> _queue = Future.value();
  (Locale, List<Reminder>)? _planned;

  @override
  bool? build() {
    final listener = AppLifecycleListener(onResume: _refresh);
    ref
      ..onDispose(listener.dispose)
      ..listen(productsProvider, (_, _) => _plan())
      ..listen(localeProvider, (_, _) => _plan())
      ..listen(reminderDaysProvider, (_, _) => _plan());
    unawaited(_start());
    return null;
  }

  Future<void> _start() async {
    try {
      final opened = await _gateway.start(
        ref.read(tappedReminderProvider.notifier).set,
      );
      if (opened != null) ref.read(tappedReminderProvider.notifier).set(opened);
    } on Exception catch (error) {
      debugPrint('Notifications did not start: $error');
    }
    await _refresh();
  }

  /// The permission or the time zone may have changed while the app was away.
  Future<void> _refresh() async {
    try {
      final allowed = await _gateway.isAllowed();
      if (!ref.mounted) return;
      _setAllowed(allowed);
    } on Exception catch (error) {
      debugPrint('Notification permission is unknown: $error');
    }
    _plan();
  }

  void _setAllowed(bool allowed) {
    // iOS drops what was scheduled before the permission, so everything is scheduled again.
    if (allowed && state != true) _planned = null;
    state = allowed;
  }

  void _plan() {
    final products = ref.read(productsProvider).value;
    final locale = ref.read(localeProvider).value;
    final days = ref.read(reminderDaysProvider);
    if (products == null || locale == null || days == null) return;
    final plan = planReminders(products, ref.read(clockProvider)(), days);
    if (_planned case (final oldLocale, final old)?
        when oldLocale == locale && listEquals(old, plan)) {
      return;
    }
    _planned = (locale, plan);

    final l10n = lookupAppLocalizations(locale);
    final messages = [
      for (final reminder in plan)
        ScheduledMessage(
          id: reminder.id,
          time: reminder.time,
          title: reminder.productName,
          body: l10n.reminderBody(reminder.daysLeft),
          payload: reminder.productId,
        ),
    ];
    _enqueue(
      () =>
          _gateway.replaceAll(messages, channelName: l10n.reminderChannelName),
    );
  }

  /// Asks once a saved product has a reminder to deliver, never earlier. The phone itself
  /// stops showing the question after the user has refused.
  Future<void> askPermissionFor(Product product) async {
    if (state == true) return;
    final days = ref.read(reminderDaysProvider) ?? defaultReminderDays;
    if (remindersFor(product, ref.read(clockProvider)(), days).isEmpty) return;
    await _request();
  }

  /// From the notice on the home screen. When the phone no longer asks, opens its settings.
  Future<void> turnOn() async {
    if (!await _request()) await _gateway.openSettings();
  }

  Future<bool> _request() async {
    try {
      final allowed = await _gateway.requestPermission();
      if (!ref.mounted) return allowed;
      _setAllowed(allowed);
      _plan();
      return allowed;
    } on Exception catch (error) {
      debugPrint('Notification permission request failed: $error');
      return false;
    }
  }

  /// For logging out.
  Future<void> clear() {
    _planned = null;
    return _enqueue(_gateway.cancelAll);
  }

  Future<void> _enqueue(Future<void> Function() call) =>
      _queue = _queue.then((_) => call()).catchError((Object error) {
        // Try again at the next change or when the app is opened again.
        _planned = null;
        debugPrint('Reminders were not scheduled: $error');
      });
}

final reminderControllerProvider = NotifierProvider<ReminderController, bool?>(
  ReminderController.new,
);
