import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/text/digits.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/data/product_fields.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/message_paper.dart';
import '../../products/presentation/product_format.dart';
import '../data/sync_store.dart';
import '../domain/product_issue.dart';

/// Changes that lost against another device. The user can bring them back.
class SyncIssuesScreen extends ConsumerWidget {
  const SyncIssuesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final issues = ref.watch(productIssuesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.issuesTitle)),
      body: issues.isEmpty
          ? MessagePaper(title: l10n.issuesDone, body: l10n.issuesDoneBody)
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: issues.length,
                    itemBuilder: (_, index) => _IssuePaper(
                      issues[index],
                      key: ValueKey(issues[index].product.id),
                    ),
                    separatorBuilder: (_, _) => const SizedBox(height: 20),
                  ),
                ),
              ),
            ),
    );
  }
}

class _IssuePaper extends ConsumerWidget {
  const _IssuePaper(this.issue, {super.key});

  final ProductIssue issue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final id = issue.product.id;

    Future<void> run(Future<void> Function(SyncStore store) action) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action(ref.read(syncStoreProvider)!);
      } on Exception {
        messenger.showSnackBar(SnackBar(content: Text(l10n.errorSave)));
      }
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(issue.product.name, style: text.titleMedium),
          ),
          const SizedBox(height: 4),
          Text(
            issue.deleted
                ? l10n.issueDeleted
                : issue.yours.isEmpty
                ? l10n.issueRejected
                : l10n.issueChanged,
            style: text.bodyMedium,
          ),
          for (final MapEntry(:key, :value) in issue.yours.entries) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: PrintedLine(),
            ),
            Text(
              _label(key, l10n),
              style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(l10n.issueYours(_value(key, value, issue.yours, l10n))),
            if (!issue.deleted)
              Text(
                l10n.issueSaved(
                  _value(key, issue.saved[key], issue.saved, l10n),
                ),
              ),
          ],
          const SizedBox(height: 20),
          if (issue.yours.isEmpty)
            OutlinedButton(
              onPressed: () => run((store) => store.keepSaved(id)),
              child: Text(l10n.issueDismiss),
            )
          else ...[
            OutlinedButton(
              onPressed: () => run((store) => store.useMine(id)),
              child: Text(
                issue.deleted ? l10n.issueRestoreProduct : l10n.issueUseMine,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => run((store) => store.keepSaved(id)),
              child: Text(
                issue.deleted ? l10n.issueKeepDeleted : l10n.issueKeepSaved,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _label(String field, AppLocalizations l10n) => switch (field) {
    'name' => l10n.nameLabel,
    'category' => l10n.categoryLabel,
    'store' => l10n.storeLabel,
    'price' => l10n.priceLabel,
    'currency' => l10n.currencyLabel,
    'purchaseDate' => l10n.purchaseDateLabel,
    'warrantyMonths' => l10n.warrantyLabel,
    'serialNumber' => l10n.serialLabel,
    'notes' => l10n.notesLabel,
    _ => l10n.receiptImage,
  };

  String _value(
    String field,
    Object? value,
    Map<String, Object?> side,
    AppLocalizations l10n,
  ) => switch ((field, value)) {
    (imageKeyField, null) => l10n.issueNoImage,
    (imageKeyField, _) => l10n.issueHasImage,
    (_, null) => l10n.issueEmpty,
    ('category', final String key) => ProductCategory.fromKey(key).label(l10n),
    ('price', final int price) => formatPrice(
      price,
      (side['currency'] ?? issue.saved['currency'])! as String,
      l10n,
    ),
    ('purchaseDate', final String date) => formatDate(
      CalendarDate.parse(date),
      l10n,
    ),
    ('warrantyMonths', final int months) => warrantyLength(months, l10n),
    _ => isolate('$value'),
  };
}
