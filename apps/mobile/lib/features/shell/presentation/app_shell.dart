import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/action_tile.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/leave_account.dart';
import '../../auth/domain/session.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/user_avatar.dart';
import '../../sync/data/sync_store.dart';

/// The three main pages with the bar below them and the menu at their side.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  bool _menuOpen = false;

  int get _index => widget.shell.currentIndex;

  /// Tapping the page that is already open does nothing.
  void _open(int index) => widget.shell.goBranch(index);

  void _back(bool didPop) {
    if (didPop) return;
    _menuOpen ? _scaffold.currentState!.closeDrawer() : _open(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      // The back button closes the menu, then returns to the products, then leaves the app.
      // Android must be told before it is pressed.
      canPop: _index == 0 && !_menuOpen,
      onPopInvokedWithResult: (didPop, _) => _back(didPop),
      child: Scaffold(
        key: _scaffold,
        onDrawerChanged: (open) => setState(() => _menuOpen = open),
        drawer: _Menu(
          index: _index,
          onOpen: (index) {
            _scaffold.currentState!.closeDrawer();
            _open(index);
          },
          onGo: (location) {
            _scaffold.currentState!.closeDrawer();
            context.go(location);
          },
          onLogout: () {
            _scaffold.currentState!.closeDrawer();
            confirmLogout(context, ref);
          },
        ),
        bottomNavigationBar: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.colors.border)),
          ),
          child: ColoredBox(
            color: context.colors.surface,
            child: Row(
              children: [
                Expanded(
                  child: NavigationBar(
                    selectedIndex: _index,
                    onDestinationSelected: _open,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.receipt_long_outlined),
                        selectedIcon: const Icon(Icons.receipt_long),
                        label: l10n.homeTitle,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.person_outline),
                        selectedIcon: const Icon(Icons.person),
                        label: l10n.myPage,
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.settings_outlined),
                        selectedIcon: const Icon(Icons.settings),
                        label: l10n.settings,
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  top: false,
                  left: false,
                  right: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: PressScale(
                      child: IconButton.filled(
                        tooltip: l10n.addProduct,
                        style: IconButton.styleFrom(
                          backgroundColor: context.colors.accent,
                          foregroundColor: context.colors.onAccent,
                          fixedSize: const Size.square(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => context.go(Routes.newProduct),
                        icon: const Icon(Icons.add, size: 28),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        body: widget.shell,
      ),
    );
  }
}

/// Opens the side menu. For the app bar of the three main pages.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).menu,
    onPressed: () => context
        .findAncestorStateOfType<_AppShellState>()
        ?._scaffold
        .currentState
        ?.openDrawer(),
    icon: const Icon(Icons.menu),
  );
}

class _Menu extends ConsumerWidget {
  const _Menu({
    required this.index,
    required this.onOpen,
    required this.onGo,
    required this.onLogout,
  });

  final int index;
  final ValueChanged<int> onOpen;
  final ValueChanged<String> onGo;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider).value;
    final issues = ref.watch(productIssuesProvider).length;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 20,
        ),
        children: [
          if (auth is SignedIn)
            _MenuHeader(user: auth.user, onTap: () => onOpen(1)),
          const SizedBox(height: 8),
          ..._inset([
            ActionTile(
              icon: Icons.receipt_long_outlined,
              label: l10n.homeTitle,
              selected: index == 0,
              onTap: () => onOpen(0),
            ),
            ActionTile(
              icon: Icons.add,
              label: l10n.addProduct,
              onTap: () => onGo(Routes.newProduct),
            ),
            if (issues > 0)
              ActionTile(
                icon: Icons.rule,
                label: '${l10n.issuesTitle} ($issues)',
                onTap: () => onGo(Routes.issues),
              ),
            const _MenuLine(),
            ActionTile(
              icon: Icons.person_outline,
              label: l10n.myPage,
              selected: index == 1,
              onTap: () => onOpen(1),
            ),
            ActionTile(
              icon: Icons.key_outlined,
              label: l10n.changePassword,
              onTap: () => onGo(Routes.changePassword),
            ),
            ActionTile(
              icon: Icons.settings_outlined,
              label: l10n.settings,
              selected: index == 2,
              onTap: () => onOpen(2),
            ),
            const _MenuLine(),
            ActionTile(
              icon: Icons.logout,
              label: l10n.logout,
              mirrored: true,
              onTap: onLogout,
            ),
          ]),
        ],
      ),
    );
  }
}

/// Keeps the selected row clear of the edges.
List<Widget> _inset(List<Widget> children) => [
  for (final child in children)
    Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: child),
];

class _MenuLine extends StatelessWidget {
  const _MenuLine();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: PrintedLine(),
  );
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader({required this.user, required this.onTap});

  final User user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            MediaQuery.paddingOf(context).top + 24,
            24,
            24,
          ),
          child: Row(
            children: [
              UserAvatar(user: user, size: 56),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium!.copyWith(color: colors.text),
                    ),
                    Text(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
