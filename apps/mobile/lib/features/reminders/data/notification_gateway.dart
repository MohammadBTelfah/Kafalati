import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' show TZDateTime;

/// A notification that is ready to schedule.
class ScheduledMessage {
  const ScheduledMessage({
    required this.id,
    required this.time,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final DateTime time;
  final String title;
  final String body;
  final String payload;
}

/// The phone's notifications. Tests replace it.
class NotificationGateway {
  NotificationGateway(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  /// Returns the payload of the notification that opened the app, if one did.
  Future<String?> start(ValueChanged<String> onTap) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // The permission is requested later, when the first reminder is needed.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload case final payload?) onTap(payload);
      },
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    return launch != null && launch.didNotificationLaunchApp
        ? launch.notificationResponse?.payload
        : null;
  }

  Future<bool> isAllowed() async {
    if (_android case final android?) {
      return await android.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  Future<bool> requestPermission() async {
    if (_android case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  Future<void> openSettings() async {
    await _android?.openAppNotificationSettings();
    await _ios?.openAppNotificationSettings();
  }

  /// Replaces every waiting notification. Those already showing stay.
  Future<void> replaceAll(
    List<ScheduledMessage> messages, {
    required String channelName,
  }) async {
    await _plugin.cancelAllPendingNotifications();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'warranty_reminders',
        channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    for (final message in messages) {
      await _plugin.zonedSchedule(
        id: message.id,
        title: message.title,
        body: message.body,
        payload: message.payload,
        // An exact moment. A changed time zone is handled by planning again.
        scheduledDate: TZDateTime.from(message.time, _utc),
        notificationDetails: details,
        // A few minutes do not matter here, so no exact-alarm permission is needed.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  /// Also removes the ones that are showing.
  Future<void> cancelAll() => _plugin.cancelAll();
}

final _utc = TZDateTime.utc(2000).location;

final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => NotificationGateway(FlutterLocalNotificationsPlugin()),
);
