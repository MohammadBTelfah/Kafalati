import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/time/calendar_date.dart';
import '../domain/product.dart';

/// The fields of a product as the API names and writes them.
typedef Fields = Map<String, Object?>;

const imageKeyField = 'receiptImageKey';

Fields fieldsOfRow(ProductRow row) => {
  ...fieldsOfProduct(toProduct(row)),
  imageKeyField: row.receiptImageKey,
};

/// Without the image, which is a file on this phone until it is uploaded.
Fields fieldsOfProduct(Product product) => {
  'name': product.name,
  'category': product.category.key,
  'store': product.store,
  'price': product.price,
  'currency': product.currency,
  'purchaseDate': '${product.purchaseDate}',
  'warrantyMonths': product.warrantyMonths,
  'serialNumber': product.serialNumber,
  'notes': product.notes,
};

/// Every field must be present. The image is set apart, because it has a file too.
ProductsCompanion companionOf(Fields fields) => ProductsCompanion(
  name: Value(fields['name']! as String),
  category: Value(ProductCategory.fromKey(fields['category']! as String)),
  store: Value(fields['store'] as String?),
  price: Value(fields['price'] as int?),
  currency: Value(fields['currency']! as String),
  purchaseDate: Value(CalendarDate.parse(fields['purchaseDate']! as String)),
  warrantyMonths: Value(fields['warrantyMonths']! as int),
  serialNumber: Value(fields['serialNumber'] as String?),
  notes: Value(fields['notes'] as String?),
);

Product toProduct(ProductRow row) => Product(
  id: row.id,
  name: row.name,
  category: row.category,
  store: row.store,
  price: row.price,
  currency: row.currency,
  purchaseDate: row.purchaseDate,
  warrantyMonths: row.warrantyMonths,
  serialNumber: row.serialNumber,
  notes: row.notes,
  receiptImage: row.receiptImage,
  receiptWaiting: row.receiptImage == null && row.receiptImageKey != null,
  createdAt: row.createdAt,
);
