import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/theme/app_colors.dart';
import 'package:kafalati/features/products/data/product_providers.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/products/presentation/home_screen.dart';
import 'package:kafalati/features/products/presentation/product_details_screen.dart';
import 'package:kafalati/features/products/presentation/product_form.dart';
import 'package:kafalati/features/products/presentation/product_row.dart';
import 'package:kafalati/features/products/presentation/receipt_carousel.dart';
import 'package:kafalati/features/products/presentation/time_left_text.dart';
import 'package:kafalati/features/welcome/presentation/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'products.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi());

  Future<ProviderContainer> start(
    WidgetTester tester, {
    List<Product> products = const [],
    String locale = 'ar',
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) async {
    final container = await pumpApp(
      tester,
      api,
      storage: {'session': api.savedSession(), 'locale': locale},
      brightness: brightness,
      textScale: textScale,
    );
    final repository = container.read(productRepositoryProvider)!;
    for (final product in products) {
      await repository.save(product);
    }
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The list builds only the products near the screen.
  Future<void> scrollToProducts(WidgetTester tester) async {
    while (find.byType(ProductRow).evaluate().isEmpty) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.byType(ProductRow).first);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> fillRequired(
    WidgetTester tester, {
    String name = 'غسالة',
  }) async {
    await tester.enterText(field('اسم المنتج'), name);
    await tap(tester, field('تاريخ الشراء'));
    await tap(tester, find.text('حسنًا'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'سنة'));
  }

  testWidgets('adds a product offline and schedules its reminders', (
    tester,
  ) async {
    await start(tester);
    api.offline = true;
    await tap(tester, find.widgetWithText(FilledButton, 'أضف منتج'));
    await tap(tester, find.text('اكتب البيانات بنفسك'));
    await fillRequired(tester);
    expect(find.textContaining('تنتهي الكفالة في'), findsOneWidget);
    await tester.enterText(field('السعر'), '١٢٫٥');
    expect(api.notifications.questions, 0);
    await tap(tester, find.widgetWithText(FilledButton, 'حفظ'));

    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(find.text('باقي 12 شهرًا'), findsOneWidget);
    expect(find.textContaining('12.500'), findsOneWidget);
    expect(find.text('26 ديسمبر 2027'), findsOneWidget);
    expect(api.notifications.questions, 1);
    expect(api.notifications.scheduled.map((m) => m.time), [
      DateTime(2027, 11, 26, 10),
      DateTime(2027, 12, 19, 10),
    ]);
  });

  testWidgets('says what is missing and saves nothing', (tester) async {
    final container = await start(tester);
    await tap(tester, find.widgetWithText(FilledButton, 'أضف منتج'));
    await tap(tester, find.text('اكتب البيانات بنفسك'));
    await tester.enterText(field('السعر'), 'abc');
    await tap(tester, find.widgetWithText(FilledButton, 'حفظ'));
    expect(find.text('اكتب اسم المنتج'), findsOneWidget);
    expect(find.text('اختر تاريخ الشراء'), findsOneWidget);
    expect(find.text('اختر مدة الكفالة'), findsOneWidget);
    expect(find.textContaining('اكتب السعر بالأرقام'), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoiceChip, 'مدة أخرى'));
    await tester.enterText(field('عدد الأشهر'), '601');
    await tap(tester, find.widgetWithText(FilledButton, 'حفظ'));
    expect(find.text('اكتب رقمًا من 1 إلى 600'), findsOneWidget);
    expect(container.read(productsProvider).value, isEmpty);
  });

  testWidgets('asks before throwing away what was typed', (tester) async {
    await start(tester);
    await tap(tester, find.widgetWithText(FilledButton, 'أضف منتج'));
    await tap(tester, find.text('اكتب البيانات بنفسك'));
    await tester.enterText(field('اسم المنتج'), 'غسالة');
    await tester.pump();
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('أكمل التعديل'));
    expect(find.byType(ProductForm), findsOneWidget);
    await tap(tester, find.byType(BackButton));
    await tap(tester, find.text('اتركها'));
    expect(find.byType(ProductForm), findsNothing);
  });

  testWidgets('searches, filters and shows all again', (tester) async {
    api.notifications.allowed = true;
    await start(
      tester,
      products: [
        endingIn(10, api.now, name: 'ثلّاجة', serialNumber: 'AB-77'),
        endingIn(200, api.now, name: 'آيفون', store: 'سمارت باي'),
        endingIn(-4, api.now, name: 'خلاط'),
      ],
    );
    expect(find.text('كفالة واحدة تنتهي خلال 30 يومًا'), findsOneWidget);
    expect(
      tester
          .widgetList<WarrantyReceipt>(find.byType(WarrantyReceipt))
          .map((receipt) => receipt.product.name),
      ['ثلّاجة', 'آيفون'],
    );
    await scrollToProducts(tester);
    expect(
      tester.widgetList<ProductRow>(find.byType(ProductRow)).first.product.name,
      'خلاط',
    );

    await tester.enterText(find.byType(TextField), 'ثلاجه');
    await tester.pumpAndSettle();
    expect(find.byType(ProductRow), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'ab-٧٧');
    await tester.pumpAndSettle();
    expect(find.text('ثلّاجة'), findsOneWidget);

    await tap(tester, find.widgetWithText(ChoiceChip, 'منتهية 1'));
    expect(find.text('لا توجد نتائج'), findsOneWidget);
    await tap(tester, find.text('اعرض الكل'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'منتهية 1'));
    expect(find.byType(ProductRow), findsOneWidget);
    expect(find.text('انتهت قبل 4 أيام'), findsOneWidget);
  });

  testWidgets('edits a product and moves its reminders', (tester) async {
    api.notifications.allowed = true;
    await start(tester, products: [endingIn(20, api.now)]);
    expect(api.notifications.scheduled, hasLength(1));
    await tap(tester, find.byType(WarrantyReceipt));
    await tap(tester, find.text('تعديل'));
    await tester.enterText(field('اسم المنتج'), 'ثلاجة المطبخ');
    await tap(tester, find.widgetWithText(ChoiceChip, 'سنتان'));
    await tap(tester, find.widgetWithText(FilledButton, 'حفظ'));
    expect(find.text('ثلاجة المطبخ'), findsOneWidget);
    expect(api.notifications.scheduled, hasLength(2));
    expect(api.notifications.scheduled.first.title, 'ثلاجة المطبخ');
  });

  testWidgets('deletes with undo', (tester) async {
    api.notifications.allowed = true;
    await start(tester, products: [endingIn(20, api.now)]);
    await tap(tester, find.byType(WarrantyReceipt));
    await tap(tester, find.text('حذف'));
    expect(find.byType(WarrantyReceipt), findsNothing);
    expect(api.notifications.scheduled, isEmpty);
    await tap(tester, find.text('تراجع'));
    expect(find.byType(WarrantyReceipt), findsOneWidget);
    expect(api.notifications.scheduled, hasLength(1));
  });

  for (final (locale, edit, delete, side) in [
    ('ar', 'تعديل', 'حذف', 1.0),
    ('en', 'Edit', 'Delete', -1.0),
  ]) {
    testWidgets('swiping offers edit and delete, $locale', (tester) async {
      api.notifications.allowed = true;
      await start(
        tester,
        locale: locale,
        products: [
          endingIn(20, api.now, name: 'A'),
          endingIn(-9, api.now, name: 'B'),
        ],
      );
      // Works on the receipt and on a row, and in both directions.
      for (final direction in [side, -side]) {
        await tester.drag(
          find.byType(WarrantyReceipt),
          Offset(direction * 120, 0),
        );
        await tester.pumpAndSettle();
        expect(find.text(delete).hitTestable(), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        // A tap on the product closes it and opens nothing.
        await tester.tapAt(tester.getCenter(find.text('A')));
        await tester.pumpAndSettle();
        expect(find.text(delete), findsNothing);
        expect(find.byType(HomeScreen), findsOneWidget);
      }

      await scrollToProducts(tester);
      await tester.ensureVisible(find.byType(ProductRow));
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(ProductRow));
      await tester.pumpAndSettle();
      await tester.tap(find.text(delete));
      await tester.pumpAndSettle();
      expect(find.byType(ProductRow), findsNothing);
      await tester.tap(find.byType(SnackBarAction));
      await tester.pumpAndSettle();
      expect(find.byType(ProductRow), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ProductRow), Offset(side * 120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text(edit));
      await tester.pumpAndSettle();
      expect(find.byType(ProductForm), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
    });
  }

  testWidgets('the bar turns orange, then red as the end comes closer', (
    tester,
  ) async {
    for (final (days, color) in [
      (31, AppColors.light.validText),
      (30, AppColors.light.soonText),
      (8, AppColors.light.soonText),
      (7, AppColors.light.expiredText),
      (0, AppColors.light.expiredText),
    ]) {
      await start(tester, products: [endingIn(days, api.now)]);
      expect(
        tester.widget<WarrantyBar>(find.byType(WarrantyBar)).color,
        color,
        reason: '$days days',
      );
      await tester.pumpWidget(const SizedBox());
      api = FakeApi();
    }
  });

  group('the receipts on top', () {
    Finder inFront(WidgetTester tester, String name) => find
        .descendant(of: find.byType(WarrantyReceipt), matching: find.text(name))
        .hitTestable();

    Future<void> startThree(WidgetTester tester) async {
      api.notifications.allowed = true;
      await start(
        tester,
        products: [
          endingIn(20, api.now, name: 'A').copyWith(price: 100000),
          endingIn(200, api.now, name: 'B').copyWith(price: 50500),
          endingIn(-9, api.now, name: 'gone').copyWith(price: 9000),
          endingIn(400, api.now, name: 'C'),
        ],
      );
    }

    testWidgets('keep moving by themselves, and wait under a finger', (
      tester,
    ) async {
      await startThree(tester);
      expect(inFront(tester, 'A'), findsOneWidget);
      // To the last one, back to the first, and on again.
      for (final name in ['B', 'C', 'B', 'A', 'B']) {
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(inFront(tester, name), findsOneWidget);
      }

      // Back by hand. In Arabic the next one comes from the left.
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(ReceiptCarousel)),
      );
      await finger.moveBy(const Offset(-30, 0));
      await finger.moveBy(const Offset(-600, 0));
      await tester.pump();
      final card = find.byType(WarrantyReceipt).first;
      final held = tester.getCenter(card);
      await tester.pump(const Duration(seconds: 9));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.getCenter(card), held);
      await finger.up();
      await tester.pumpAndSettle();
      expect(inFront(tester, 'A'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(inFront(tester, 'B'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(inFront(tester, 'A'));
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailsScreen), findsOneWidget);
    });

    testWidgets('stay still when the phone asks for less motion', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await startThree(tester);
      await tester.pump(const Duration(seconds: 9));
      expect(inFront(tester, 'A'), findsOneWidget);
    });

    testWidgets('the value and the timeline cover running warranties', (
      tester,
    ) async {
      await startThree(tester);
      expect(find.textContaining('150.500'), findsOneWidget);
      expect(find.text('المنتجات التي بلا سعر غير محسوبة'), findsOneWidget);
      final pin = find.bySemanticsLabel(RegExp('^C, '));
      await tester.ensureVisible(pin);
      await tester.pumpAndSettle();
      await tester.tap(pin);
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailsScreen), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
    });
  });

  testWidgets('a refused permission is explained and can be changed', (
    tester,
  ) async {
    api.notifications.answer = false;
    await start(tester, products: [endingIn(20, api.now)]);
    expect(find.textContaining('الإشعارات مغلقة'), findsOneWidget);
    await tap(tester, find.text('فعّل الإشعارات'));
    expect(api.notifications.settingsOpened, 1);

    // Allowed in the phone settings, then back to the app.
    api.notifications.allowed = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('الإشعارات مغلقة'), findsNothing);
  });

  testWidgets('a day later the time left is right after coming back', (
    tester,
  ) async {
    api.notifications.allowed = true;
    await start(tester, products: [endingIn(0, api.now)]);
    expect(find.text('تنتهي اليوم'), findsOneWidget);
    api.now = api.now.add(const Duration(days: 1));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('انتهت أمس'), findsOneWidget);
  });

  testWidgets('tapping a reminder opens its product', (tester) async {
    final product = endingIn(20, api.now);
    await start(tester, products: [product]);
    api.notifications.tap(product.id);
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    expect(find.text('ثلاجة'), findsOneWidget);
  });

  testWidgets('a reminder can start the app, even for a deleted product', (
    tester,
  ) async {
    api.notifications.launchedFrom = 'gone';
    await start(tester);
    expect(find.text('المنتج غير موجود'), findsOneWidget);
    await tap(tester, find.text('ارجع إلى منتجاتي'));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('logging out warns, then clears products and reminders', (
    tester,
  ) async {
    api.database = memoryDatabase();
    addTearDown(api.database!.close);
    api.notifications.allowed = true;
    await start(tester, products: [endingIn(20, api.now)]);
    await tester.pumpAndSettle();
    await chooseInMenu(tester, 'تسجيل الخروج');
    await tap(tester, find.text('إلغاء'));
    expect(find.byType(WarrantyReceipt), findsOneWidget);

    await tester.pumpAndSettle();
    await chooseInMenu(tester, 'تسجيل الخروج');
    await tap(tester, find.text('اخرج'));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(api.notifications.scheduled, isEmpty);
    final rows = await api.database!.select(api.database!.products).get();
    expect(rows, isEmpty);
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('fits large text on a small dark screen, $locale', (
      tester,
    ) async {
      // Any overflow fails the test by itself.
      await start(
        tester,
        locale: locale,
        brightness: Brightness.dark,
        textScale: 2,
        products: [
          endingIn(
            10,
            api.now,
            name: 'ثلاجة سامسونج بابين مع موزع مياه وصانعة ثلج',
            store: 'معرض الأجهزة المنزلية الكبير',
            serialNumber: 'RS68A8820S9-0123456789-ABCDEF',
          ).copyWith(price: 123456789, notes: 'ملاحظة طويلة ' * 10),
          // The list below the receipt.
          endingIn(
            400,
            api.now,
            name: 'ثلاجة سامسونج بابين مع موزع مياه وصانعة ثلج',
            store: 'معرض الأجهزة المنزلية الكبير',
          ),
        ],
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await scrollToProducts(tester);
      await tap(tester, find.byType(ProductRow).first);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, find.byIcon(Icons.edit_outlined));
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.byType(ProductForm), findsOneWidget);
    });
  }
}
