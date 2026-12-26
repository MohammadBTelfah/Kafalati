import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../settings/data/settings_controller.dart';
import '../../welcome/presentation/splash_screen.dart';
import '../data/authenticator.dart';

/// Long enough to take a photo or pick a file in another app.
const lockAfter = Duration(minutes: 1);

/// Sits above every page and dialog. What is below keeps its state, but cannot be seen, heard
/// or touched while the app is locked.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late final AppLifecycleListener _lifecycle;

  /// Null until the settings are read.
  bool? _locked;

  /// Hides the products in the phone's list of open apps.
  bool _covered = false;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: () => setState(() => _covered = true),
      onHide: () => _leftAt = ref.read(clockProvider)(),
      onResume: _return,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _return() {
    final leftAt = _leftAt;
    _leftAt = null;
    setState(() {
      _covered = false;
      if (_locked == true || leftAt == null) return;
      final away = ref.read(clockProvider)().difference(leftAt);
      // A clock that was set back counts as a long time.
      if (_lockOn && (away >= lockAfter || away.isNegative)) {
        _locked = true;
        FocusManager.instance.primaryFocus?.unfocus();
      }
    });
  }

  bool get _lockOn => ref.read(settingsProvider).value?.lock ?? false;

  void _unlock() => setState(() {
    _locked = false;
    _leftAt = null;
  });

  @override
  Widget build(BuildContext context) {
    final lockOn = ref.watch(settingsProvider.select((s) => s.value?.lock));
    // Switching the lock on later does not lock at once.
    _locked ??= lockOn;
    final signedIn = ref.watch(signedInUserIdProvider) != null;
    final ready = ref.watch(splashDoneProvider);
    // Signing in with a password is enough.
    ref.listen(signedInUserIdProvider, (_, userId) {
      if (userId == null) _unlock();
    });

    final active = signedIn && ready && lockOn == true;
    final locked = active && _locked == true;
    final hidden = locked || (active && _covered);
    return Stack(
      children: [
        Offstage(
          offstage: hidden,
          child: ExcludeFocus(excluding: hidden, child: widget.child),
        ),
        if (locked)
          Positioned.fill(child: LockScreen(onUnlocked: _unlock))
        else if (hidden)
          Positioned.fill(
            child: ColoredBox(
              color: context.colors.header,
              child: const Center(child: BrandMark(size: 96)),
            ),
          ),
      ],
    );
  }
}

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({required this.onUnlocked, super.key});

  final VoidCallback onUnlocked;

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _asking = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_ask()));
  }

  Future<void> _ask() async {
    if (_asking || !mounted) return;
    setState(() {
      _asking = true;
      _failed = false;
    });
    final result = await ref
        .read(authenticatorProvider)
        .authenticate(AppLocalizations.of(context));
    if (!mounted) return;
    setState(() {
      _asking = false;
      _failed = result == AuthResult.failed;
    });
    switch (result) {
      case AuthResult.success:
        widget.onUnlocked();
      case AuthResult.unavailable:
        // Removing the phone's own code needs that code, so this is the owner.
        await ref.read(settingsProvider.notifier).setLock(on: false);
        if (mounted) widget.onUnlocked();
      case AuthResult.canceled || AuthResult.failed:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: colors.header,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: BrandMark(size: 96)),
                    const SizedBox(height: 24),
                    Text(
                      l10n.lockTitle,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall!.copyWith(
                        color: colors.onHeader,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _failed ? l10n.lockFailed : l10n.lockReason,
                        textAlign: TextAlign.center,
                        style: text.bodyMedium!.copyWith(
                          color: colors.onHeader,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    FilledButton.icon(
                      onPressed: _ask,
                      icon: const Icon(Icons.lock_open_outlined),
                      label: Text(l10n.lockOpen),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
