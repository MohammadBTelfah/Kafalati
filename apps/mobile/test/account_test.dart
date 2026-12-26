import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/features/account/account_form.dart';
import 'package:kafalati/features/account/my_page_screen.dart';
import 'package:kafalati/features/lock/data/authenticator.dart';
import 'package:kafalati/features/lock/presentation/lock_gate.dart';
import 'package:kafalati/features/products/data/product_providers.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/products/presentation/home_screen.dart';
import 'package:kafalati/features/products/presentation/product_details_screen.dart';
import 'package:kafalati/features/products/presentation/receipt_carousel.dart';
import 'package:kafalati/features/products/presentation/warranty_stamp.dart';
import 'package:kafalati/features/settings/data/product_export.dart';
import 'package:kafalati/features/settings/data/settings_controller.dart';
import 'package:kafalati/features/settings/presentation/settings_screen.dart';
import 'package:kafalati/features/welcome/presentation/welcome_screen.dart';
import 'package:kafalati/l10n/app_localizations_ar.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'products.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi()..notifications.allowed = true);

  Future<ProviderContainer> start(
    WidgetTester tester, {
    List<Product> products = const [],
    Settings settings = const Settings(),
    String locale = 'ar',
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    final container = await pumpApp(
      tester,
      api,
      storage: {
        'session': api.savedSession(),
        'settings': jsonEncode(settings.toJson()),
        'locale': locale,
      },
      brightness: brightness,
      textScale: textScale,
    );
    for (final product in products) {
      await container.read(productRepositoryProvider)!.save(product);
    }
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Long pages build only what is near the screen.
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 100);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(IconData icon) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );
  final openMyPage = tab(Icons.person_outline);
  final openSettings = tab(Icons.settings_outlined);
  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('the bar and the menu open every page, and back returns home', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, openMyPage);
    expect(find.byType(MyPageScreen), findsOneWidget);
    await chooseInMenu(tester, 'الإعدادات');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);

    // Back closes an open menu first, then goes home.
    await tap(tester, find.byTooltip('القائمة'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);

    await chooseInMenu(tester, 'تغيير كلمة السر');
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    expect(find.byType(MyPageScreen), findsOneWidget);
  });

  testWidgets('back closes the menu before it leaves the app', (tester) async {
    await start(tester);
    await tap(tester, find.byTooltip('القائمة'));
    // Android asks this before the button is pressed.
    final shell = tester.widget<PopScope>(
      find.ancestor(
        of: find.byType(NavigationBar),
        matching: find.byWidgetPredicate((widget) => widget is PopScope),
      ),
    );
    expect(shell.canPop, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('shows and edits the profile', (tester) async {
    await start(tester, products: [endingIn(20, api.now)]);
    await tap(tester, openMyPage);
    expect(find.text('سارة أحمد'), findsOneWidget);
    expect(find.textContaining(email), findsOneWidget);
    expect(find.text('1 يناير 2026'), findsOneWidget);

    await tap(tester, find.text('تعديل بياناتي'));
    await tester.enterText(field('الاسم الكامل'), 'x1');
    await tester.enterText(field('رقم الهاتف'), '12');
    await tap(tester, find.text('حفظ'));
    expect(find.textContaining('اكتب اسمك بالحروف'), findsOneWidget);
    expect(find.textContaining('الرقم غير صحيح'), findsOneWidget);

    await tester.enterText(field('الاسم الكامل'), 'سارة خالد');
    // The country stays the same as before.
    await tester.enterText(field('رقم الهاتف'), '٠٧٨ ١٢٣ ٤٥٦٧');
    await tap(tester, find.text('حفظ'));
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('سارة خالد'), findsOneWidget);
    expect(api.phone, '+962781234567');
  });

  testWidgets('says that editing needs a connection', (tester) async {
    await start(tester);
    await tap(tester, openMyPage);
    await tap(tester, find.text('تعديل بياناتي'));
    api.offline = true;
    await tap(tester, find.text('حفظ'));
    expect(find.textContaining('لا يوجد اتصال'), findsOneWidget);
    expect(find.byType(EditProfileScreen), findsOneWidget);
  });

  testWidgets('changes the password, and every field has an eye', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, openMyPage);
    await tap(tester, find.text('تغيير كلمة السر'));
    for (var i = 0; i < 3; i++) {
      EditableText text() => tester
          .widgetList<EditableText>(find.byType(EditableText))
          .elementAt(i);
      expect(text().obscureText, isTrue);
      await tap(tester, find.byTooltip('إظهار كلمة السر').first);
      expect(text().obscureText, isFalse);
    }

    Future<void> submit(String current, String next, String again) async {
      await tester.enterText(field('كلمة السر الحالية'), current);
      await tester.enterText(field('كلمة السر الجديدة'), next);
      await tester.enterText(field('تأكيد كلمة السر'), again);
      await tap(tester, find.text('حفظ'));
    }

    await submit(password, password, 'other');
    expect(find.textContaining('مختلفة عن الحالية'), findsOneWidget);
    expect(find.textContaining('غير متطابقتين'), findsOneWidget);
    await submit('wrong', 'a different passphrase', 'a different passphrase');
    expect(find.text('كلمة السر الحالية غير صحيحة'), findsOneWidget);
    await submit(password, 'a different passphrase', 'a different passphrase');
    expect(find.text('تغيّرت كلمة السر'), findsOneWidget);
    expect(api.currentPassword, 'a different passphrase');
    expect(find.byType(MyPageScreen), findsOneWidget);
  });

  testWidgets('deletes the account only after asking, and only online', (
    tester,
  ) async {
    final container = await start(tester, products: [endingIn(20, api.now)]);
    await tap(tester, openMyPage);
    await tap(tester, find.text('حذف الحساب'));
    await tap(tester, find.text('إلغاء'));
    api.offline = true;
    await tap(tester, find.text('حذف الحساب'));
    await tap(tester, find.text('احذف حسابي'));
    expect(find.textContaining('لا يوجد اتصال'), findsWidgets);
    expect(container.read(productsProvider).value, hasLength(1));

    api.offline = false;
    // The message goes away and frees the button below it.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, find.text('حذف الحساب'));
    await tap(tester, find.text('احذف حسابي'));
    expect(api.accountDeleted, isTrue);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('تم حذف حسابك'), findsOneWidget);
    expect(api.notifications.scheduled, isEmpty);
  });

  testWidgets('changes theme, language and reminder times', (tester) async {
    await start(tester, products: [endingIn(50, api.now)]);
    expect(api.notifications.scheduled, hasLength(2));
    await tap(tester, openSettings);
    await tap(tester, find.text('داكن'));
    expect(
      Theme.of(tester.element(find.byType(SettingsScreen))).brightness,
      Brightness.dark,
    );
    await tap(tester, find.text('14 يومًا'));
    expect(api.notifications.scheduled, hasLength(3));
    for (final days in ['30 يومًا', '14 يومًا', '7 أيام']) {
      await tap(tester, find.text(days));
    }
    expect(find.textContaining('لن يصلك أي تذكير'), findsOneWidget);
    expect(api.notifications.scheduled, isEmpty);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tap(tester, find.text('English'));
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('exports the products', (tester) async {
    await start(tester, products: [endingIn(50, api.now)]);
    await tap(tester, openSettings);
    await tester.scrollUntilVisible(find.text('صدّر المنتجات'), 200);
    await tap(tester, find.text('صدّر المنتجات'));
    expect(api.sharer.name, 'kafalati-2026-12-26.csv');
    expect(utf8.decode(api.sharer.bytes!), contains('"ثلاجة"'));
  });

  test('exported text can never run as a formula', () {
    final product = endingIn(50, api.now).copyWith(
      name: '=HYPERLINK("http://x")',
      store: '  +1',
      notes: 'a "b", c',
      price: 12500,
    );
    final csv = utf8.decode(
      productsCsv([product], product.purchaseDate, AppLocalizationsAr()),
    );
    expect(csv, contains('"\'=HYPERLINK(""http://x"")"'));
    expect(csv, contains('"\'  +1"'));
    expect(csv, contains('"a ""b"", c"'));
    expect(csv, contains('"12.500","JOD"'));
  });

  group('the lock', () {
    const on = Settings(lock: true);

    testWidgets('is switched on and off only by the owner', (tester) async {
      final container = await start(tester);
      bool isOn() => container.read(settingsProvider).value!.lock;
      await tap(tester, openSettings);
      final toggle = find.byType(SwitchListTile);
      await tester.scrollUntilVisible(toggle, 200);
      api.authenticator.answer = AuthResult.unavailable;
      await tap(tester, toggle);
      expect(find.textContaining('فعّل قفل الشاشة'), findsOneWidget);
      expect(isOn(), isFalse);
      api.authenticator.answer = AuthResult.success;
      await tap(tester, toggle);
      expect(isOn(), isTrue);
      expect(find.byType(LockScreen), findsNothing);
      api.authenticator.answer = AuthResult.canceled;
      await tap(tester, toggle);
      expect(isOn(), isTrue);
    });

    testWidgets('hides everything until the owner is confirmed', (
      tester,
    ) async {
      api.authenticator.answer = AuthResult.failed;
      await start(tester, settings: on, products: [endingIn(20, api.now)]);
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text('ثلاجة'), findsNothing);
      expect(find.textContaining('لم نتأكد منك'), findsOneWidget);
      api.authenticator.answer = AuthResult.success;
      await tap(tester, find.text('افتح القفل'));
      expect(find.byType(LockScreen), findsNothing);
      expect(find.text('ثلاجة'), findsOneWidget);
    });

    testWidgets('returns after a minute away, and keeps what was open', (
      tester,
    ) async {
      await start(tester, settings: on);
      expect(api.authenticator.questions, 1);
      await tap(tester, openMyPage);
      await tap(tester, find.text('تعديل بياناتي'));
      await tester.enterText(field('الاسم الكامل'), 'لم يُحفظ');
      await leaveAndReturn(tester, api, const Duration(seconds: 59));
      expect(find.byType(LockScreen), findsNothing);
      api.authenticator.answer = AuthResult.canceled;
      await leaveAndReturn(tester, api, lockAfter);
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text('لم يُحفظ'), findsNothing);
      api.authenticator.answer = AuthResult.success;
      await tap(tester, find.text('افتح القفل'));
      expect(find.text('لم يُحفظ'), findsOneWidget);
    });

    testWidgets('covers the app in the list of open apps', (tester) async {
      await start(tester, settings: on, products: [endingIn(20, api.now)]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('ثلاجة'), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('ثلاجة'), findsOneWidget);
    });

    testWidgets('ends with the account on this phone', (tester) async {
      final container = await start(tester, settings: on);
      await chooseInMenu(tester, 'تسجيل الخروج');
      await tap(tester, find.text('اخرج'));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(container.read(settingsProvider).value!.lock, isFalse);
    });
  });

  group('motion', () {
    testWidgets('never delays a tap', (tester) async {
      final container = await start(tester);
      await container
          .read(productRepositoryProvider)!
          .save(endingIn(20, api.now));
      // The first frame with the product: it is still fading in.
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byType(WarrantyReceipt));
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailsScreen), findsOneWidget);
    });

    testWidgets('stamps a saved product once, where it can be seen', (
      tester,
    ) async {
      final knocks = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            knocks.add(call.arguments);
          }
          return null;
        },
      );
      await start(tester, products: [endingIn(20, api.now)]);
      await tap(tester, find.byType(WarrantyReceipt));
      expect(knocks, isEmpty);
      await tap(tester, find.text('تعديل'));
      await tap(tester, find.text('حفظ'));
      expect(find.byType(WarrantyStamp).hitTestable(), findsOneWidget);
      expect(knocks, ['HapticFeedbackType.mediumImpact']);
    });

    testWidgets('a deleted receipt tears without blocking the next page', (
      tester,
    ) async {
      await start(
        tester,
        products: [endingIn(20, api.now), endingIn(50, api.now)],
      );
      await tap(tester, find.byType(WarrantyReceipt).first);
      await tester.ensureVisible(find.text('حذف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      expect(find.byType(Drawer), findsOneWidget);
    });

    testWidgets('stops when the phone asks for less', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      final container = await start(tester);
      await container
          .read(productRepositoryProvider)!
          .save(endingIn(20, api.now));
      await tester.pump();
      await tester.pump();
      final fade = find.ancestor(
        of: find.byType(WarrantyReceipt),
        matching: find.byType(FadeTransition),
      );
      expect(tester.widget<FadeTransition>(fade.first).opacity.value, 1);
      await tester.pumpAndSettle();
    });
  });

  for (final locale in ['ar', 'en']) {
    for (final brightness in Brightness.values) {
      testWidgets('new pages are easy to read and tap, $locale $brightness', (
        tester,
      ) async {
        Future<void> check() async {
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        api.authenticator.answer = AuthResult.canceled;
        await start(
          tester,
          locale: locale,
          brightness: brightness,
          textScale: 2,
          settings: const Settings(lock: true),
        );
        await check();
        api.authenticator.answer = AuthResult.success;
        await tap(tester, find.byIcon(Icons.lock_open_outlined));
        await tap(tester, find.byIcon(Icons.menu));
        await check();
        await tap(tester, find.byIcon(Icons.key_outlined));
        await check();
        await tap(tester, find.byType(BackButton));
        await check();
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await tester.pumpAndSettle();
        await check();
        await tap(tester, openSettings);
        await check();
        await tester.drag(find.byType(ListView), const Offset(0, -900));
        await tester.pumpAndSettle();
        await check();
      });
    }
  }
}
