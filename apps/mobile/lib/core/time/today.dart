import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'calendar_date.dart';

/// The phone's clock. Tests replace it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Checked again whenever the app comes back to the screen, because days pass in between.
class Today extends Notifier<CalendarDate> {
  @override
  CalendarDate build() {
    final clock = ref.watch(clockProvider);
    final listener = AppLifecycleListener(
      onResume: () => state = CalendarDate.fromDateTime(clock()),
    );
    ref.onDispose(listener.dispose);
    return CalendarDate.fromDateTime(clock());
  }
}

final todayProvider = NotifierProvider<Today, CalendarDate>(Today.new);
