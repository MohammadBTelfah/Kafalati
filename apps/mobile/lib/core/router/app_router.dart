import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/account/account_form.dart';
import '../../features/account/my_page_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/products/presentation/home_screen.dart';
import '../../features/products/presentation/product_details_screen.dart';
import '../../features/products/presentation/product_form_screen.dart';
import '../../features/reminders/presentation/reminder_controller.dart';
import '../../features/scan/presentation/add_product_screen.dart';
import '../../features/settings/data/settings_controller.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/shell/presentation/app_shell.dart';
import '../../features/sync/presentation/sync_issues_screen.dart';
import '../../features/welcome/presentation/splash_screen.dart';
import '../../features/welcome/presentation/welcome_screen.dart';
import 'routes.dart';

const _publicRoutes = {Routes.welcome, Routes.login, Routes.register};

final routerProvider = Provider<GoRouter>((ref) {
  // Null while the saved session or settings are being read, or the logo is still showing.
  AuthState? readAuth() =>
      ref.read(splashDoneProvider) && ref.read(settingsProvider).hasValue
      ? ref.read(authControllerProvider).value
      : null;
  final auth = ValueNotifier(readAuth());
  ref
    ..listen(authControllerProvider, (_, _) => auth.value = readAuth())
    ..listen(splashDoneProvider, (_, _) => auth.value = readAuth())
    ..listen(settingsProvider, (_, _) => auth.value = readAuth())
    ..onDispose(auth.dispose);

  final root = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: Routes.starting,
    refreshListenable: auth,
    redirect: (_, state) {
      final location = state.matchedLocation;
      return switch (auth.value) {
        null => Routes.starting,
        SignedOut(:final expired) =>
          _publicRoutes.contains(location)
              ? null
              : (expired ? Routes.login : Routes.welcome),
        SignedIn() =>
          _publicRoutes.contains(location) || location == Routes.starting
              ? Routes.home
              : null,
      };
    },
    routes: [
      GoRoute(path: Routes.starting, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const WelcomeScreen(),
        routes: [
          GoRoute(
            path: 'login',
            builder: (_, _) => const AuthScreen(mode: AuthMode.login),
          ),
          GoRoute(
            path: 'register',
            builder: (_, _) => const AuthScreen(mode: AuthMode.register),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, _) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'changes',
                    parentNavigatorKey: root,
                    builder: (_, _) => const SyncIssuesScreen(),
                  ),
                  GoRoute(
                    path: 'products/new',
                    parentNavigatorKey: root,
                    builder: (_, _) => const AddProductScreen(),
                  ),
                  GoRoute(
                    path: 'products/:id',
                    parentNavigatorKey: root,
                    builder: (_, state) =>
                        ProductDetailsScreen(id: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: root,
                        builder: (_, state) =>
                            ProductFormScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.myPage,
                builder: (_, _) => const MyPageScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: root,
                    builder: (_, _) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'password',
                    parentNavigatorKey: root,
                    builder: (_, _) => const ChangePasswordScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  // Works from every page. Waits for the logo when a reminder starts the app.
  void openTapped() {
    final productId = ref.read(tappedReminderProvider);
    if (productId == null || auth.value is! SignedIn) return;
    ref.read(tappedReminderProvider.notifier).set(null);
    router.go(Routes.product(productId));
  }

  auth.addListener(openTapped);
  ref.listen(tappedReminderProvider, (_, _) => openTapped());
  ref.onDispose(router.dispose);
  return router;
});
