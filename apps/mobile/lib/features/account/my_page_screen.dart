import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exception.dart';
import '../../core/router/routes.dart';
import '../../core/text/digits.dart';
import '../../core/theme/app_colors.dart';
import '../../core/time/calendar_date.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/receipt_paper.dart';
import '../../l10n/app_localizations.dart';
import '../auth/domain/session.dart';
import '../auth/presentation/account_photo.dart';
import '../auth/presentation/auth_controller.dart';
import '../auth/presentation/auth_fields.dart';
import '../products/data/product_providers.dart';
import '../products/presentation/product_format.dart';
import '../shell/presentation/app_shell.dart';
import 'leave_account.dart';

/// The user's own page: see, change and delete everything about the account.
class MyPageScreen extends ConsumerStatefulWidget {
  const MyPageScreen({super.key});

  @override
  ConsumerState<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends ConsumerState<MyPageScreen> {
  bool _deleting = false;

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final leave = ref.read(leaveAccountProvider);
    final confirmed = await confirmDanger(
      context,
      title: l10n.deleteAccountTitle,
      body: l10n.deleteAccountBody,
      action: l10n.deleteAccountConfirm,
    );
    if (!confirmed || !mounted) return;
    setState(() => _deleting = true);
    String message;
    try {
      await leave.deleteAccount();
      message = l10n.accountDeleted;
    } on ApiException catch (error) {
      message = apiErrorMessage(error, l10n);
    }
    if (mounted) setState(() => _deleting = false);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider).value;
    return Scaffold(
      appBar: AppBar(leading: const MenuButton(), title: Text(l10n.myPage)),
      body: auth is! SignedIn
          ? null
          : ListView(
              padding: pagePadding(context),
              children: [
                _ProfilePaper(auth.user),
                const SizedBox(height: 20),
                Panel(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      ActionTile(
                        icon: Icons.edit_outlined,
                        label: l10n.editProfile,
                        onTap: () => context.go(Routes.editProfile),
                      ),
                      ActionTile(
                        icon: Icons.key_outlined,
                        label: l10n.changePassword,
                        onTap: () => context.go(Routes.changePassword),
                      ),
                      ActionTile(
                        icon: Icons.logout,
                        label: l10n.logout,
                        mirrored: true,
                        onTap: () => confirmLogout(context, ref),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Panel(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      ActionTile(
                        icon: Icons.delete_outline,
                        label: _deleting
                            ? l10n.deletingAccount
                            : l10n.deleteAccount,
                        color: context.colors.expiredText,
                        onTap: _deleting ? null : _delete,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _ProfilePaper extends ConsumerWidget {
  const _ProfilePaper(this.user);

  final User user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(productsProvider).value;
    return ReceiptPaper(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: AccountPhoto(user: user)),
          const SizedBox(height: 12),
          Semantics(
            header: true,
            child: Text(
              user.fullName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: PrintedLine(),
          ),
          PrintedField(l10n.emailLabel, isolate(user.email)),
          PrintedField(l10n.phoneLabel, isolate(user.phone)),
          if (products != null)
            PrintedField(l10n.savedProducts, '${products.length}'),
          PrintedField(
            l10n.memberSince,
            formatDate(
              CalendarDate.fromDateTime(user.createdAt.toLocal()),
              l10n,
            ),
          ),
        ],
      ),
    );
  }
}
