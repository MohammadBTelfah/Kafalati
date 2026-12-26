import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// The themes as small pictures of the home screen.
class ThemeChoice extends StatelessWidget {
  const ThemeChoice({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (final (mode, label) in [
          (ThemeMode.system, l10n.themeSystem),
          (ThemeMode.light, l10n.themeLight),
          (ThemeMode.dark, l10n.themeDark),
        ])
          Expanded(
            child: _Option(
              mode: mode,
              label: label,
              selected: mode == selected,
              onTap: () => onSelected(mode),
            ),
          ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              Container(
                height: 88,
                clipBehavior: Clip.antiAlias,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? colors.primary : colors.border,
                    width: selected ? 2 : 1,
                  ),
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (mode != ThemeMode.dark)
                      const Expanded(child: _Screen(AppColors.light)),
                    if (mode != ThemeMode.light)
                      const Expanded(child: _Screen(AppColors.dark)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[
                      Icon(Icons.check, size: 16, color: colors.primary),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: selected ? colors.text : colors.textSecondary,
                          fontWeight: selected ? FontWeight.w600 : null,
                        ),
                      ),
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

/// A receipt above two rows.
class _Screen extends StatelessWidget {
  const _Screen(this.colors);

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    Widget bar(double height, Color color) => Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return ColoredBox(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
        child: Column(
          spacing: 8,
          children: [
            Container(
              height: 32,
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              alignment: Alignment.topCenter,
              color: AppColors.light.surface,
              child: bar(4, AppColors.light.soonText),
            ),
            bar(8, colors.border),
            bar(8, colors.border),
          ],
        ),
      ),
    );
  }
}
