import 'package:flutter/foundation.dart';

/// A day without a time or time zone, written as YYYY-MM-DD. The same rules as the API.
@immutable
class CalendarDate implements Comparable<CalendarDate> {
  CalendarDate(int year, int month, int day)
    : _utc = DateTime.utc(year, month, day);

  /// The day on the user's own calendar.
  CalendarDate.fromDateTime(DateTime date)
    : this(date.year, date.month, date.day);

  factory CalendarDate.parse(String value) {
    final match = _format.firstMatch(value);
    if (match == null) throw FormatException('Not a calendar date', value);
    final date = CalendarDate(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    // DateTime would silently turn 31 February into 3 March.
    if (date.toString() != value) {
      throw FormatException('Not a calendar date', value);
    }
    return date;
  }

  static final _format = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  // UTC days always have 24 hours, so counting days is exact.
  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// Clamps to the last valid day: 31 January + 1 month is 28 or 29 February.
  CalendarDate addMonths(int months) {
    final lastDay = DateTime.utc(year, month + months + 1, 0).day;
    return CalendarDate(year, month + months, day < lastDay ? day : lastDay);
  }

  CalendarDate addDays(int days) => CalendarDate(year, month, day + days);

  /// Negative when [other] is earlier.
  int daysUntil(CalendarDate other) => other._utc.difference(_utc).inDays;

  /// Whole months until a later date.
  int monthsUntil(CalendarDate other) {
    final months = (other.year - year) * 12 + other.month - month;
    return addMonths(months).compareTo(other) > 0 ? months - 1 : months;
  }

  /// This day at a time on the phone's clock.
  DateTime at(int hour) => DateTime(year, month, day, hour);

  @override
  int compareTo(CalendarDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is CalendarDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => _utc.toIso8601String().substring(0, 10);
}
