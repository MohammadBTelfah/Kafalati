import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../data/sync_store.dart';
import 'sync_controller.dart';

/// Says in one line whether the products are safe in the account.
class SyncStatusLine extends ConsumerWidget {
  const SyncStatusLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final color = context.colors.textSecondary;
    final sync = ref.watch(syncControllerProvider);
    final (icon, message) = switch (sync) {
      SyncState(error: ApiException.offline, pending: 0) => (
        Icons.cloud_off_outlined,
        l10n.syncOffline,
      ),
      SyncState(error: ApiException.offline) => (
        Icons.cloud_off_outlined,
        l10n.syncWaiting,
      ),
      SyncState(error: _?) => (Icons.sync_problem, l10n.syncFailed),
      SyncState(running: true, :final pending) when pending > 0 => (
        Icons.cloud_upload_outlined,
        l10n.syncSaving,
      ),
      _ => (Icons.cloud_done_outlined, l10n.syncSaved),
    };
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Shown on the home screen while the user has something to decide.
class SyncIssuesNotice extends ConsumerWidget {
  const SyncIssuesNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(productIssuesProvider).length;
    if (count == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Notice(
        color: colors.soonBackground,
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.rule, color: colors.soonText),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.issuesNotice(count),
                    style: Theme.of(context).textTheme.bodyMedium!
                        .copyWith(color: colors.soonText),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: colors.soonText,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => context.go(Routes.issues),
                    child: Text(l10n.issuesOpen),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
