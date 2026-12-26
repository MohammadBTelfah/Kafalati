import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../auth/data/auth_providers.dart';
import '../auth/presentation/auth_controller.dart';
import '../products/data/product_providers.dart';
import '../reminders/presentation/reminder_controller.dart';
import '../settings/data/settings_controller.dart';
import '../sync/presentation/sync_controller.dart';

/// Ends the use of the account on this phone, and removes what belongs to it.
class LeaveAccount {
  const LeaveAccount(this._ref);

  final Ref _ref;

  Future<void> logout() async {
    await _ref.read(syncControllerProvider.notifier).stop();
    await _clearPhone();
  }

  /// Deletes everything on the server first. Throws an [ApiException] when that fails, and
  /// then nothing has changed on the phone.
  Future<void> deleteAccount() async {
    await _ref.read(syncControllerProvider.notifier).stop();
    try {
      await _ref.read(profileApiProvider).deleteAccount();
    } on ApiException {
      // Starts again.
      _ref
        ..invalidate(syncControllerProvider)
        ..read(syncControllerProvider);
      rethrow;
    }
    await _clearPhone();
  }

  Future<void> _clearPhone() async {
    await _ref.read(productRepositoryProvider)?.clear();
    await _ref.read(cleanUpProvider)(all: true);
    await _ref.read(reminderControllerProvider.notifier).clear();
    // The next person on this phone may not be able to open the lock.
    await _ref.read(settingsProvider.notifier).setLock(on: false);
    await _ref.read(authControllerProvider.notifier).logout();
  }
}

final leaveAccountProvider = Provider<LeaveAccount>(LeaveAccount.new);

/// Asks first, and warns about changes that would be lost.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final unsent = ref.read(syncControllerProvider).pending > 0;
  final leave = ref.read(leaveAccountProvider);
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await confirmDanger(
    context,
    title: l10n.logoutTitle,
    body: unsent ? l10n.logoutUnsent : l10n.logoutBody,
    action: unsent ? l10n.logoutAnyway : l10n.logoutConfirm,
  );
  if (!confirmed) return;
  messenger.clearSnackBars();
  await leave.logout();
}

Future<bool> confirmDanger(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(AppLocalizations.of(context).cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: context.colors.expiredText,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
