import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/time/calendar_date.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/domain/money.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_format.dart';
import '../../products/presentation/status_label.dart';

/// A table that spreadsheet apps open with the Arabic text intact.
Uint8List productsCsv(
  List<Product> products,
  CalendarDate today,
  AppLocalizations l10n,
) {
  final rows = [
    [
      l10n.nameLabel,
      l10n.categoryLabel,
      l10n.storeLabel,
      l10n.purchaseDateLabel,
      l10n.warrantyMonthsLabel,
      l10n.warrantyEndLabel,
      l10n.exportStatus,
      l10n.priceLabel,
      l10n.currencyLabel,
      l10n.serialLabel,
      l10n.notesLabel,
    ],
    for (final product in products)
      [
        product.name,
        product.category.label(l10n),
        product.store ?? '',
        '${product.purchaseDate}',
        '${product.warrantyMonths}',
        '${product.warrantyEnd}',
        product.status(today).label(l10n),
        if (product.price case final price?)
          formatAmount(price, currencyOf(product.currency), grouped: false)
        else
          '',
        product.price == null ? '' : product.currency,
        product.serialNumber ?? '',
        product.notes ?? '',
      ],
  ];
  final text = rows.map((row) => row.map(_cell).join(',')).join('\r\n');
  // The mark at the start tells Excel that the file is UTF-8.
  return utf8.encode('\u{feff}$text\r\n');
}

/// Spreadsheet apps run a cell that starts with one of these as a formula, and the text may
/// come from a stranger's receipt.
final _formula = RegExp(r'^\s*[=+\-@]|^[\t\r]');

String _cell(String value) {
  final safe = _formula.hasMatch(value) ? "'$value" : value;
  return '"${safe.replaceAll('"', '""')}"';
}

/// Hands a file to another app that the user picks.
class FileSharer {
  const FileSharer();

  Future<void> share(String name, Uint8List bytes, Rect origin) async {
    final folder = Directory(
      p.join((await getTemporaryDirectory()).path, 'export'),
    );
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, name));
    try {
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'text/csv')],
          sharePositionOrigin: origin,
        ),
      );
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  /// The share plugin keeps its own copy, because the other app may read it later.
  Future<void> deleteCopies() async {
    final copies = Directory(
      p.join((await getTemporaryDirectory()).path, 'share_plus'),
    );
    if (await copies.exists()) await copies.delete(recursive: true);
  }
}

final fileSharerProvider = Provider<FileSharer>((ref) => const FileSharer());
