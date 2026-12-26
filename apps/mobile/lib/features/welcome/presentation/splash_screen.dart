import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../l10n/app_localizations.dart';

const splashDuration = Duration(seconds: 2);

/// True once the logo has been on screen long enough. The router waits for it.
class SplashDone extends Notifier<bool> {
  @override
  bool build() => false;

  void finish() => state = true;
}

final splashDoneProvider = NotifierProvider<SplashDone, bool>(SplashDone.new);

/// Continues the phone's own launch screen: the logo stays where it is and the name appears.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  // 160 / 108 * 288 * 0.42: the logo size on the Android launch screen.
  static const _markSize = 179.0;

  Timer? _timer;
  bool _nameVisible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      splashDuration,
      ref.read(splashDoneProvider.notifier).finish,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _nameVisible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 350);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.header,
        body: SizedBox.expand(
          child: Column(
            children: [
              const Spacer(),
              const BrandMark(size: _markSize),
              // Same height above and below, so the logo stays in the exact center.
              Expanded(
                child: AnimatedSlide(
                  offset: _nameVisible ? Offset.zero : const Offset(0, 0.06),
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _nameVisible ? 1 : 0,
                    duration: duration,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            Text(
                              l10n.appName,
                              style: text.displaySmall!.copyWith(
                                color: colors.onHeader,
                              ),
                            ),
                            Text(
                              l10n.tagline,
                              style: text.bodyLarge!.copyWith(
                                color: colors.onHeader,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
