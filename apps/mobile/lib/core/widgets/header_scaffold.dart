import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// A page that starts with the plum header. The color stays behind the status bar while the
/// page scrolls, so the clock and icons remain readable.
class HeaderScaffold extends StatelessWidget {
  const HeaderScaffold({required this.body, super.key});

  final Widget body;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      body: ColoredBox(
        color: context.colors.header,
        child: SafeArea(
          left: false,
          right: false,
          bottom: false,
          child: ColoredBox(color: context.colors.background, child: body),
        ),
      ),
    ),
  );
}
