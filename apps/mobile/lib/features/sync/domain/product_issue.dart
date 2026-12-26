import '../../products/domain/product.dart';

/// A change the server did not take. The user decides what happens to it.
class ProductIssue {
  const ProductIssue({
    required this.product,
    required this.deleted,
    required this.rejected,
    required this.saved,
    required this.yours,
  });

  final Product product;

  /// Another device deleted the product.
  final bool deleted;

  /// The server refused the change. The phone still has it.
  final bool rejected;

  /// The product's values now, and the ones that lost against them, by the API's field names.
  final Map<String, Object?> saved;
  final Map<String, Object?> yours;
}
