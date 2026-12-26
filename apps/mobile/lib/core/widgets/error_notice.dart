import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'receipt_paper.dart';

/// An error message in words with an icon. Screen readers announce it when it appears.
class ErrorNotice extends StatelessWidget {
  const ErrorNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      liveRegion: true,
      child: Notice(
        color: colors.expiredBackground,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 24, color: colors.expiredText),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: colors.expiredText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
