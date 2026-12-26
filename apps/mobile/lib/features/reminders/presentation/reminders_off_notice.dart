import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import 'reminder_controller.dart';

class RemindersOffNotice extends ConsumerWidget {
  const RemindersOffNotice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Notice(
      color: colors.soonBackground,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.notifications_off_outlined, color: colors.soonText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.remindersOff,
                  style: Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: colors.soonText),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.soonText,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => unawaited(
                    ref.read(reminderControllerProvider.notifier).turnOn(),
                  ),
                  child: Text(l10n.remindersTurnOn),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
