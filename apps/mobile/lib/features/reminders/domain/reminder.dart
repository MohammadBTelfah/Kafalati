import 'package:flutter/foundation.dart';

import '../../products/domain/product.dart';

/// Days before the warranty ends that can be chosen. The ids below depend on this order.
const reminderOptions = [60, 30, 14, 7, 1];
const defaultReminderDays = [30, 7];

/// Reminders arrive in the morning, while shops and service centers are open.
const reminderHour = 10;

/// iOS keeps only 64 waiting notifications per app and drops the rest. The later ones are
/// scheduled the next time the app opens.
const maxReminders = 60;

@immutable
class Reminder {
  const Reminder({
    required this.productId,
    required this.productName,
    required this.daysLeft,
    required this.time,
  });

  final String productId;
  final String productName;
  final int daysLeft;
  final DateTime time;

  /// The same reminder always gets the same id, so a new one never replaces another that is
  /// still showing. Android ids have 32 bits.
  int get id =>
      int.parse(productId.substring(0, 7), radix: 16) * reminderOptions.length +
      reminderOptions.indexOf(daysLeft);

  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.productId == productId &&
      other.productName == productName &&
      other.daysLeft == daysLeft &&
      other.time.isAtSameMomentAs(time);

  @override
  int get hashCode => Object.hash(productId, productName, daysLeft);
}

/// The reminders of one product that are still ahead.
List<Reminder> remindersFor(
  Product product,
  DateTime now, [
  List<int> reminderDays = defaultReminderDays,
]) => [
  for (final days in reminderDays)
    if (product.warrantyEnd.addDays(-days).at(reminderHour) case final time
        when time.isAfter(now))
      Reminder(
        productId: product.id,
        productName: product.name,
        daysLeft: days,
        time: time,
      ),
];

/// Everything to schedule, the nearest first.
List<Reminder> planReminders(
  Iterable<Product> products,
  DateTime now, [
  List<int> reminderDays = defaultReminderDays,
]) {
  final all = [
    for (final product in products) ...remindersFor(product, now, reminderDays),
  ]..sort((a, b) => a.time.compareTo(b.time));
  return all.take(maxReminders).toList();
}
