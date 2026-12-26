import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import 'product_form.dart';
import 'product_loader.dart';

/// Edits the product with [id].
class ProductFormScreen extends StatelessWidget {
  const ProductFormScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).editProduct)),
    body: ProductLoader(
      id: id,
      builder: (product) => ProductForm(product: product),
    ),
  );
}
