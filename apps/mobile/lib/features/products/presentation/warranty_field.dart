import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/text/digits.dart';
import '../../../core/text/ltr_align.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'product_format.dart';

/// The common lengths as one tap, and any other number of months by typing.
class WarrantyField extends StatefulWidget {
  const WarrantyField({
    required this.initial,
    required this.onChanged,
    this.helper,
    super.key,
  });

  final int? initial;
  final Widget? helper;

  /// Null while there is no valid length.
  final ValueChanged<int?> onChanged;

  @override
  State<WarrantyField> createState() => _WarrantyFieldState();
}

class _WarrantyFieldState extends State<WarrantyField> {
  static const _common = [6, 12, 24, 36, 60];

  late int? _selected = widget.initial;
  late bool _other = _selected != null && !_common.contains(_selected);
  late final _months = TextEditingController(
    text: _other ? '$_selected' : null,
  );

  @override
  void dispose() {
    _months.dispose();
    super.dispose();
  }

  static int? _parse(String text) {
    final months = int.tryParse(westernDigits(text.trim()));
    return months != null && months >= 1 && months <= 600 ? months : null;
  }

  void _select(int? months, {required bool other}) {
    setState(() {
      _selected = months;
      _other = other;
    });
    widget.onChanged(months);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    return FormField<void>(
      validator: (_) =>
          _selected == null && !_other ? l10n.warrantyRequired : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.warrantyLabel, style: text.bodyMedium),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final months in _common)
                ChoiceChip(
                  label: Text(warrantyLength(months, l10n)),
                  selected: !_other && _selected == months,
                  onSelected: (_) => _select(months, other: false),
                ),
              ChoiceChip(
                label: Text(l10n.warrantyOther),
                selected: _other,
                onSelected: (_) => _select(_parse(_months.text), other: true),
              ),
            ],
          ),
          ?widget.helper,
          if (field.errorText case final error?)
            Text(
              error,
              style: text.bodyMedium!.copyWith(color: colors.expiredText),
            ),
          if (_other) ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _months,
              autofocus: widget.initial == null,
              textDirection: TextDirection.ltr,
              textAlign: ltrAlign(context),
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(3)],
              onChanged: (value) => _select(_parse(value), other: true),
              validator: (value) =>
                  _parse(value ?? '') == null ? l10n.warrantyInvalid : null,
              decoration: InputDecoration(labelText: l10n.warrantyMonthsLabel),
            ),
          ],
        ],
      ),
    );
  }
}
