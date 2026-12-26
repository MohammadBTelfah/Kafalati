import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'receipt_paper.dart';

/// The space around a page that is one column, which stays narrow on wide screens.
EdgeInsets pagePadding(BuildContext context) => EdgeInsets.symmetric(
  horizontal: math.max(20, (MediaQuery.sizeOf(context).width - 480) / 2),
  vertical: 20,
);

/// One thing to do, as a line on the page.
class ActionTile extends StatelessWidget {
  const ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.mirrored = false,
    this.selected = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final bool selected;

  /// For icons with a direction that Flutter does not turn around by itself.
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.colors.primary;
    return ListTile(
      minTileHeight: 56,
      selected: selected,
      onTap: onTap,
      leading: Transform.flip(
        flipX: mirrored && Directionality.of(context) == TextDirection.rtl,
        child: Icon(icon, color: color),
      ),
      title: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge!
            .copyWith(color: this.color),
      ),
    );
  }
}

/// A label and its value, as one line of a receipt.
class PrintedField extends StatelessWidget {
  const PrintedField(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: MergeSemantics(
        // Label and value share a line, as on a receipt, unless they are too long for it.
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            children: [
              Text(label, style: text.bodyMedium),
              Text(
                value,
                style: text.bodyLarge!.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A titled part of a page, on its own receipt.
class PaperSection extends StatelessWidget {
  const PaperSection({
    required this.title,
    required this.children,
    this.body,
    super.key,
  });

  final String title;
  final String? body;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.titleMedium),
            ),
            if (body case final body?) Text(body, style: text.bodyMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
