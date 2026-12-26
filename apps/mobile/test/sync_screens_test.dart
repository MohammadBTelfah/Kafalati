import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/features/products/data/product_providers.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/sync/presentation/sync_controller.dart';
import 'package:kafalati/features/sync/presentation/sync_issues_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'products.dart';

void main() {
  late FakeApi api;
  setUp(() => api = FakeApi()..notifications.allowed = true);

  Future<ProviderContainer> start(
    WidgetTester tester, {
    String locale = 'ar',
    double textScale = 1,
  }) => pumpApp(
    tester,
    api,
    storage: {'session': api.savedSession(), 'locale': locale},
    textScale: textScale,
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> sync(WidgetTester tester, ProviderContainer container) async {
    // Waiting for it would hang: nothing moves in a widget test without pumping.
    unawaited(container.read(syncControllerProvider.notifier).sync());
    await tester.pumpAndSettle();
  }

  /// Saves a product, and lets another device change it before [edited] is sent.
  Future<Product> conflict(
    WidgetTester tester,
    ProviderContainer container,
    Product Function(Product product) edited, {
    Map<String, Object?> elsewhere = const {},
  }) async {
    final repository = container.read(productRepositoryProvider)!;
    final product = endingIn(50, api.now).copyWith(price: 12500);
    await repository.save(product);
    await sync(tester, container);
    api.server.products[product.id]!.addAll(elsewhere);
    await repository.save(edited(product));
    await sync(tester, container);
    return product;
  }

  testWidgets('says whether products are safe in the account', (tester) async {
    final container = await start(tester);
    final repository = container.read(productRepositoryProvider)!;
    await repository.save(endingIn(50, api.now));
    await tester.pumpAndSettle();
    expect(find.text('محفوظ في حسابك'), findsOneWidget);

    api.offline = true;
    await sync(tester, container);
    expect(find.textContaining('منتجاتك ظاهرة من هاتفك'), findsOneWidget);
    await repository.save(endingIn(60, api.now, name: 'غسالة'));
    await tester.pumpAndSettle();
    expect(find.textContaining('وينتقل إلى حسابك'), findsOneWidget);

    // Logging out now would lose the washing machine.
    await tester.pumpAndSettle();
    await chooseInMenu(tester, 'تسجيل الخروج');
    expect(find.textContaining('ستضيع'), findsOneWidget);
    await tap(tester, find.text('إلغاء'));

    api.offline = false;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(find.text('محفوظ في حسابك'), findsOneWidget);
    expect(api.server.products, hasLength(2));
  });

  testWidgets('products return after logging out and in', (tester) async {
    final container = await start(tester);
    await container
        .read(productRepositoryProvider)!
        .save(endingIn(50, api.now));
    await tester.pumpAndSettle();
    await chooseInMenu(tester, 'تسجيل الخروج');
    expect(find.textContaining('ترجع عندما تسجّل الدخول'), findsOneWidget);
    await tap(tester, find.text('اخرج'));

    await open(tester, 'تسجيل الدخول');
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
    await tap(tester, find.widgetWithText(FilledButton, 'دخول'));
    expect(find.text('ثلاجة'), findsOneWidget);
  });

  testWidgets('shows both values and brings the edit back', (tester) async {
    final container = await start(tester);
    final product = await conflict(
      tester,
      container,
      (p) => p.copyWith(price: 13000),
      elsewhere: {'price': 9000},
    );
    await tap(tester, find.text('راجع التغييرات'));
    expect(find.textContaining('13.000'), findsOneWidget);
    expect(find.textContaining('9.000'), findsOneWidget);
    await tap(tester, find.text('استعد تعديلي'));
    expect(find.text('لا يوجد شيء للمراجعة'), findsOneWidget);
    expect(api.server.products[product.id]!['price'], 13000);
  });

  testWidgets('leaves a product deleted when asked to', (tester) async {
    final container = await start(tester);
    await conflict(
      tester,
      container,
      (p) => p.copyWith(name: 'غسالة'),
      elsewhere: {'deletedAt': '2026-12-26T07:00:00.000Z'},
    );
    // The notice must be reachable although no product is left.
    await tap(tester, find.text('راجع التغييرات'));
    expect(find.textContaining('حُذف المنتج من جهاز آخر'), findsOneWidget);
    await tap(tester, find.text('اتركه محذوفًا'));
    await tap(tester, find.byType(BackButton));
    expect(find.text('راجع التغييرات'), findsNothing);
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('the review page fits large text, $locale', (tester) async {
      final container = await start(tester, locale: locale, textScale: 2);
      await conflict(
        tester,
        container,
        (p) => p.copyWith(
          category: ProductCategory.tools,
          notes: 'ملاحظة طويلة جدًا عن هذا المنتج وعن مكان الشراء',
          warrantyMonths: 30,
        ),
        elsewhere: {'category': 'phones', 'notes': 'x', 'warrantyMonths': 24},
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tester.scrollUntilVisible(
        find.byType(TextButton),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(tester, find.byType(TextButton).first);
      expect(find.byType(SyncIssuesScreen), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -1500));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
