import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/media/photo_picker.dart';
import 'package:kafalati/features/auth/data/auth_providers.dart';
import 'package:kafalati/features/auth/presentation/user_avatar.dart';
import 'package:kafalati/features/products/presentation/home_screen.dart';
import 'package:kafalati/features/welcome/presentation/splash_screen.dart';
import 'package:kafalati/features/welcome/presentation/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi());

  final submit = find.widgetWithText(FilledButton, 'إنشاء الحساب');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> choosePhoto(WidgetTester tester, String source) async {
    await tap(tester, find.text('أضف صورتك'));
    await tap(tester, find.text(source));
  }

  Future<void> fill(
    WidgetTester tester, {
    String email = email,
    String confirmation = password,
  }) async {
    final values = ['سارة أحمد', '٠٧٩ ٠٠٠ ٠٠٠٠', email, password, confirmation];
    for (final (index, value) in values.indexed) {
      await tester.enterText(find.byType(TextFormField).at(index), value);
    }
  }

  testWidgets('shows the logo first, then the welcome page', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, api, waitForSplash: false);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('كفالتي'), findsOneWidget);

    await tester.pump(splashDuration);
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('تسجيل جديد'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('back from a form returns to the welcome page', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('registers with every field and uploads the photo', (
    tester,
  ) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await choosePhoto(tester, 'اختر من الصور');
    expect(api.picker.sources, [PhotoSource.gallery]);
    expect(find.text('غيّر الصورة'), findsOneWidget);

    await fill(tester);
    await tap(tester, submit);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(api.registered, {
      'fullName': 'سارة أحمد',
      'phone': '+962790000000',
      'email': email,
      'password': password,
    });
    expect(api.photo, photoBytes);
    expect(tester.widget<Avatar>(find.byType(Avatar)).photo, photoBytes);
  });

  testWidgets('a failed photo keeps the account and can be tried again', (
    tester,
  ) async {
    api.rejectPhotos = true;
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await choosePhoto(tester, 'التقط صورة');
    await fill(tester);
    await tap(tester, submit);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.textContaining('حسابك جاهز'), findsOneWidget);

    api.rejectPhotos = false;
    await tap(tester, find.byTooltip('حسابي'));
    await tap(tester, find.text('أضف صورتك'));
    await tap(tester, find.text('اختر من الصور'));
    expect(api.photo, photoBytes);
    expect(find.text('تم حفظ صورتك'), findsOneWidget);

    await tap(tester, find.text('غيّر الصورة'));
    await tap(tester, find.text('احذف الصورة'));
    expect(api.photo, isNull);
    expect(tester.widget<Avatar>(find.byType(Avatar)).photo, isNull);
  });

  testWidgets('explains a refused camera and stays usable', (tester) async {
    api.picker.denied = true;
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await choosePhoto(tester, 'التقط صورة');
    expect(find.textContaining('ما قدرنا نفتح الكاميرا'), findsOneWidget);
    await fill(tester);
    await tap(tester, submit);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(api.photo, isNull);
  });

  testWidgets('the keyboard moves through the text fields', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await tester.showKeyboard(find.byType(TextFormField).first);
    for (final value in ['سارة أحمد', '0790000000', email, password]) {
      tester.testTextInput.enterText(value);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
    }
    tester.testTextInput.enterText(password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('checks every field before calling the server', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await tap(tester, submit);
    expect(find.textContaining('اكتب اسمك'), findsOneWidget);
    expect(find.textContaining('الرقم غير صحيح'), findsOneWidget);
    expect(find.text('اكتب بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    expect(find.textContaining('كلمة السر لازم'), findsOneWidget);

    await fill(tester, confirmation: 'something else');
    await tap(tester, submit);
    expect(find.text('كلمتا السر غير متطابقتين'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('keeps the form when the email is taken', (tester) async {
    await pumpApp(tester, api);
    await open(tester, 'تسجيل جديد');
    await fill(tester, email: 'taken@example.com');
    await tap(tester, submit);
    expect(find.text('هذا البريد مسجّل من قبل. جرّب الدخول'), findsOneWidget);
    expect(find.text('سارة أحمد'), findsOneWidget);
    await fill(tester);
    await tap(tester, submit);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  test('a profile change during a token refresh keeps both', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final repository = createContainer(api).read(authRepositoryProvider);
    final session = await repository.register(registration);
    final refresh = repository.refresh('access-1');
    await repository.updateUser(session.user.copyWith(photoVersion: 'new'));
    await refresh;
    expect(repository.session?.user.photoVersion, 'new');
    expect(repository.session?.tokens.accessToken, 'access-2');
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'new pages are readable and tappable in ${brightness.name} mode',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpApp(tester, api, brightness: brightness);
        Future<void> check() async {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        await check();
        await open(tester, 'تسجيل جديد');
        await check();
        await tap(tester, submit);
        await check();
        semantics.dispose();
      },
    );
  }

  testWidgets('new pages fit a small phone with text at 200%', (tester) async {
    await pumpApp(tester, api, textScale: 2);
    await open(tester, 'تسجيل جديد');
    await choosePhoto(tester, 'اختر من الصور');
    await tap(tester, submit);
    await fill(tester);
    await tap(tester, submit);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
