import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/features/products/data/product_providers.dart';
import 'package:kafalati/features/products/domain/product.dart';
import 'package:kafalati/features/products/presentation/product_details_screen.dart';
import 'package:kafalati/features/products/presentation/product_form.dart';
import 'package:kafalati/features/scan/presentation/receipt_image.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_api.dart';
import 'products.dart';

Map<String, Object?> _found(Object value, [double confidence = 0.9]) => {
  'value': value,
  'confidence': confidence,
};

void main() {
  late FakeApi api;
  setUp(() {
    api = FakeApi()
      ..notifications.allowed = true
      ..scan = {
        'name': _found('ثلاجة سامسونج', 0.7),
        'category': _found('kitchen', 0.7),
        'store': null,
        'price': _found(485500),
        'currency': _found('JOD'),
        'purchaseDate': _found('2026-11-14'),
        'warrantyMonths': _found(24),
        'serialNumber': _found('RS68A8820S9'),
      };
  });

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<List<Product> Function()> openAdd(
    WidgetTester tester, {
    double textScale = 1,
    String locale = 'ar',
  }) async {
    final container = await pumpApp(
      tester,
      api,
      storage: {'session': api.savedSession(), 'locale': locale},
      textScale: textScale,
    );
    await tap(tester, find.byType(FilledButton));
    return () => container.read(productsProvider).value!;
  }

  String textOf(WidgetTester tester, String label) => tester
      .widget<TextFormField>(find.widgetWithText(TextFormField, label))
      .controller!
      .text;

  testWidgets('reads a receipt and saves only after the review', (
    tester,
  ) async {
    final products = await openAdd(tester);
    await tap(tester, find.text('افتح الكاميرا'));

    expect(find.text('راجع البيانات'), findsOneWidget);
    expect(products(), isEmpty);
    expect(textOf(tester, 'اسم المنتج'), 'ثلاجة سامسونج');
    expect(textOf(tester, 'السعر'), '485.500');
    expect(textOf(tester, 'المتجر'), isEmpty);
    // Only the name and the category were unsure.
    expect(find.text('تأكد منه، قد لا يكون صحيحًا'), findsNWidgets(2));
    // The image went to the image server without the user's token.
    expect(api.uploadHeaders!.keys, isNot(contains('Authorization')));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المنتج'),
      'ثلاجة المطبخ',
    );
    await tester.pump();
    expect(find.text('تأكد منه، قد لا يكون صحيحًا'), findsOneWidget);

    await tap(tester, find.text('حفظ'));
    expect(find.byType(ProductDetailsScreen), findsOneWidget);
    final saved = products().single;
    expect(saved.name, 'ثلاجة المطبخ');
    expect('${saved.warrantyEnd}', '2028-11-14');
    expect(api.receipts.files.keys, [saved.receiptImage]);

    await tap(tester, find.byType(ReceiptThumbnail));
    expect(find.byType(ReceiptViewer), findsOneWidget);
    await tap(tester, find.byTooltip('تكبير'));
    await tap(tester, find.byTooltip('تصغير'));
  });

  testWidgets('offline, the image is kept and the rest is typed', (
    tester,
  ) async {
    final products = await openAdd(tester);
    api.offline = true;
    await tap(tester, find.text('اختر من الصور'));
    expect(find.textContaining('لا يوجد اتصال'), findsOneWidget);
    await tap(tester, find.text('اكتب البيانات بنفسك'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'اسم المنتج'),
      'غسالة',
    );
    await tap(tester, find.widgetWithText(TextFormField, 'تاريخ الشراء'));
    await tap(tester, find.text('حسنًا'));
    await tap(tester, find.widgetWithText(ChoiceChip, 'سنة'));
    await tap(tester, find.text('حفظ'));
    expect(products().single.receiptImage, isNotNull);
  });

  testWidgets('a failure can be tried again', (tester) async {
    final scan = api.scan;
    api.scan = null;
    await openAdd(tester);
    await tap(tester, find.text('افتح الكاميرا'));
    expect(find.textContaining('قراءة الفواتير لا تعمل'), findsOneWidget);
    api
      ..scan = scan
      ..rejectReceipts = true;
    await tap(tester, find.text('جرّب مرة ثانية'));
    expect(find.textContaining('هذه الصورة لا تعمل'), findsOneWidget);
    api.rejectReceipts = false;
    await tap(tester, find.text('جرّب مرة ثانية'));
    expect(find.byType(ProductForm), findsOneWidget);
  });

  testWidgets('an unreadable receipt says so and invents nothing', (
    tester,
  ) async {
    api.scan = {};
    await openAdd(tester);
    await tap(tester, find.text('افتح الكاميرا'));
    expect(find.textContaining('لم نستطع قراءة الفاتورة'), findsOneWidget);
    expect(textOf(tester, 'اسم المنتج'), isEmpty);
    expect(textOf(tester, 'تاريخ الشراء'), isEmpty);
    expect(textOf(tester, 'السعر'), isEmpty);
  });

  testWidgets('a refused camera leaves the other ways open', (tester) async {
    api.picker.denied = true;
    await openAdd(tester);
    await tap(tester, find.text('افتح الكاميرا'));
    expect(find.textContaining('فعّل الإذن'), findsOneWidget);
    await tap(tester, find.text('اكتب البيانات بنفسك'));
    expect(find.byType(ProductForm), findsOneWidget);
  });

  testWidgets('images are replaced, removed and cleaned up', (tester) async {
    final container = await pumpApp(
      tester,
      api,
      storage: {'session': api.savedSession()},
    );
    final repository = container.read(productRepositoryProvider)!;
    final image = await api.receipts.save(photoBytes);
    await repository.save(endingIn(50, api.now).copyWith(receiptImage: image));
    await tap(tester, find.text('ثلاجة'));
    expect(find.byType(ReceiptThumbnail), findsOneWidget);
    await tap(tester, find.text('تعديل'));
    await tap(tester, find.text('غيّر صورة الفاتورة'));
    await tap(tester, find.text('احذف الصورة'));
    await tap(tester, find.text('حفظ'));
    expect(find.byType(ReceiptThumbnail), findsNothing);

    await tap(tester, find.byType(BackButton));
    await tester.pumpAndSettle();
    await chooseInMenu(tester, 'تسجيل الخروج');
    await tap(tester, find.text('اخرج'));
    expect(api.receipts.files, isEmpty);
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('fits large text, $locale', (tester) async {
      await openAdd(tester, textScale: 2, locale: locale);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await tap(tester, find.byIcon(Icons.photo_camera_outlined));
      expect(find.byType(ProductForm), findsOneWidget);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
