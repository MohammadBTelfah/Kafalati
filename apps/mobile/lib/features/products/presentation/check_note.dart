import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Asks the user to check a value that was not read clearly.
class CheckNote extends StatelessWidget {
  const CheckNote({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.colors.soonText;
    return Row(
      children: [
        Icon(Icons.error_outline, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            AppLocalizations.of(context).scanCheck,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
