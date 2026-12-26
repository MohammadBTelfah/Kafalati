import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/time/calendar_date.dart';

void main() {
  CalendarDate date(String value) => CalendarDate.parse(value);

  test('adds months and clamps to the last valid day', () {
    // The same cases as the API tests.
    expect('${date('2026-01-31').addMonths(1)}', '2026-02-28');
    expect('${date('2028-01-31').addMonths(1)}', '2028-02-29');
    expect('${date('2028-02-29').addMonths(12)}', '2029-02-28');
    expect('${date('2026-12-15').addMonths(1)}', '2027-01-15');
    expect('${date('2026-08-31').addMonths(18)}', '2028-02-29');
  });

  test('counts days across daylight saving changes', () {
    expect(date('2026-03-01').daysUntil(date('2026-11-30')), 274);
    expect(date('2026-12-26').daysUntil(date('2026-12-25')), -1);
    expect('${date('2026-12-26').addDays(-30)}', '2026-11-26');
  });

  test('counts whole months', () {
    expect(date('2026-12-26').monthsUntil(date('2027-12-26')), 12);
    expect(date('2026-12-26').monthsUntil(date('2027-12-25')), 11);
    expect(date('2026-01-31').monthsUntil(date('2026-02-28')), 1);
  });

  test('rejects days that do not exist', () {
    for (final value in ['2026-02-31', '2026-13-01', '26-1-1', '']) {
      expect(() => date(value), throwsFormatException, reason: value);
    }
  });
}
