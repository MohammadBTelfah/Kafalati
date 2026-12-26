import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/time/calendar_date.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/reminders/domain/reminder.dart';

import 'products.dart';

void main() {
  final now = DateTime(2026, 12, 26, 9);

  test('the status changes on the right days', () {
    expect(WarrantyStatus.fromDaysLeft(31), WarrantyStatus.valid);
    expect(WarrantyStatus.fromDaysLeft(30), WarrantyStatus.soon);
    expect(WarrantyStatus.fromDaysLeft(0), WarrantyStatus.soon);
    expect(WarrantyStatus.fromDaysLeft(-1), WarrantyStatus.expired);
  });

  test('reminds 30 and 7 days before, in the morning', () {
    final product = endingIn(100, now);
    final end = product.warrantyEnd;
    expect(remindersFor(product, now).map((r) => r.time), [
      end.addDays(-30).at(10),
      end.addDays(-7).at(10),
    ]);
  });

  test('skips the reminders that have passed', () {
    expect(remindersFor(endingIn(20, now), now).single.daysLeft, 7);
    expect(remindersFor(endingIn(3, now), now), isEmpty);
    // The 7th day itself, before and after ten.
    final product = endingIn(7, now);
    expect(remindersFor(product, now), hasLength(1));
    expect(remindersFor(product, DateTime(2026, 12, 26, 10)), isEmpty);
  });

  test('keeps the nearest ones within the iOS limit', () {
    final plan = planReminders([
      for (var i = 0; i < 100; i++) endingIn(400 - i, now),
    ], now);
    expect(plan, hasLength(maxReminders));
    expect(plan.map((r) => r.id).toSet(), hasLength(maxReminders));
    for (var i = 1; i < plan.length; i++) {
      expect(plan[i].time.isBefore(plan[i - 1].time), isFalse);
    }
    expect(
      CalendarDate.fromDateTime(plan.first.time),
      endingIn(301, now).warrantyEnd.addDays(-30),
    );
  });
}
