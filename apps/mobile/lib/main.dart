import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['IBM Plex Sans Arabic'], license);
  });
  // Dates and numbers use the same 0-9 everywhere, like the receipts themselves.
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
  runApp(const ProviderScope(child: KafalatiApp()));
}
