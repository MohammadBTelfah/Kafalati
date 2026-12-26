import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/theme/app_colors.dart';
import 'package:kafalati/features/auth/presentation/auth_screen.dart';
import 'package:kafalati/features/products/presentation/home_screen.dart';
import 'package:kafalati/features/welcome/presentation/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi());

  final fields = find.byType(TextFormField);
  final submit = find.byType(FilledButton);

  Future<void> fillAndSubmit(
    WidgetTester tester, {
    String email = email,
    String password = password,
  }) async {
    await tester.enterText(fields.first, email);
    await tester.enterText(fields.last, password);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
  }

  testWidgets('starts in Arabic, right to left', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل الدخول');
    expect(find.text('أهلًا بعودتك'), findsOneWidget);
    final direction = Directionality.of(tester.element(fields.first));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('switches to English and remembers it', (tester) async {
    await pumpApp(tester, api);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await open(tester, 'Log in');
    expect(find.text('Welcome back'), findsOneWidget);
    expect(Directionality.of(tester.element(fields.first)), TextDirection.ltr);

    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, api, storage: {'locale': 'en'});
    expect(find.text('Never lose a warranty again'), findsOneWidget);
  });

  testWidgets('logs in and out', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل الدخول');
    await fillAndSubmit(tester);
    expect(find.byType(HomeScreen), findsOneWidget);

    await chooseInMenu(tester, 'تسجيل الخروج');
    await tester.tap(find.text('اخرج'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('checks the fields before calling the server', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل الدخول');
    await fillAndSubmit(tester, email: 'sara', password: '');
    expect(find.text('اكتب بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    expect(find.text('اكتب كلمة السر'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('explains a wrong password and a lost connection', (
    tester,
  ) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل الدخول');
    await fillAndSubmit(tester, password: 'wrong');
    expect(find.text('البريد أو كلمة السر غير صحيحة'), findsOneWidget);

    api.offline = true;
    await fillAndSubmit(tester);
    expect(find.textContaining('لا يوجد اتصال'), findsOneWidget);
    // The form is usable again.
    api.offline = false;
    await fillAndSubmit(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('opens offline with a saved session', (tester) async {
    final storage = {'session': api.savedSession()};
    api.offline = true;
    await pumpApp(tester, api, storage: storage);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('explains why it signed out when the session has ended', (
    tester,
  ) async {
    final storage = {'session': api.savedSession()};
    api.endSession();
    await pumpApp(tester, api, storage: storage);
    expect(find.text('انتهت جلستك. ادخل مرة ثانية'), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('is readable and tappable in ${brightness.name} mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final storage = {'session': api.savedSession()};
      await pumpApp(tester, api, brightness: brightness);
      await open(tester, 'تسجيل الدخول');
      // The form is on a receipt, which is bright paper in both themes.
      expect(tester.element(fields.first).colors, AppColors.light);
      expect(
        tester.element(find.byType(AuthScreen)).colors,
        brightness == Brightness.dark ? AppColors.dark : AppColors.light,
      );
      await fillAndSubmit(tester, password: 'wrong');
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, api, storage: storage, brightness: brightness);
      expect(find.byType(HomeScreen), findsOneWidget);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });
  }

  testWidgets('fits a small phone with text at 200%', (tester) async {
    // An overflow is reported as an exception, which fails the test.
    await pumpApp(tester, api, textScale: 2);
    await open(tester, 'تسجيل الدخول');
    await fillAndSubmit(tester, email: 'sara', password: '');
    await fillAndSubmit(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
