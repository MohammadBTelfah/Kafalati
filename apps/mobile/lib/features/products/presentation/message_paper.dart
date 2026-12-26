import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/receipt_paper.dart';

/// A short message on a receipt, for screens with nothing else to show.
class MessagePaper extends StatelessWidget {
  const MessagePaper({
    required this.title,
    required this.body,
    this.action,
    super.key,
  });

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: ReceiptPaper(
            builder: (context) => Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: PrintedLine(),
                ),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (action case final action?) ...[
                  const SizedBox(height: 20),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
