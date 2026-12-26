import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../core/motion/motion.dart';
import '../../../core/router/routes.dart';
import '../../../core/storage/receipt_files.dart';
import '../../../core/text/digits.dart';
import '../../../core/text/ltr_align.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/calendar_date.dart';
import '../../../core/time/today.dart';
import '../../../core/widgets/action_bar.dart';
import '../../../core/widgets/error_notice.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/photo_sheet.dart';
import '../../reminders/presentation/reminder_controller.dart';
import '../../scan/domain/scan_result.dart';
import '../../scan/presentation/receipt_image.dart';
import '../data/product_providers.dart';
import '../domain/money.dart';
import '../domain/product.dart';
import 'check_note.dart';
import 'product_format.dart';
import 'warranty_field.dart';
import 'warranty_stamp.dart';

/// The fields the reading was not sure about.
enum _Field { name, category, store, price, purchaseDate, warranty, serial }

/// Adds a product, or edits [product]. Nothing is saved before the user presses save.
class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({this.product, this.scan, this.image, super.key});

  final Product? product;

  /// Fills the form of a new product.
  final ScanResult? scan;

  /// The photo of a new product's receipt.
  final Uint8List? image;

  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  final _form = GlobalKey<FormState>();
  late final _initial = widget.product;
  late final _scan = widget.scan;
  late final _name = TextEditingController(
    text: _initial?.name ?? _scan?.name?.value,
  );
  late final _store = TextEditingController(
    text: _initial?.store ?? _scan?.store?.value,
  );
  late final _serial = TextEditingController(
    text: _initial?.serialNumber ?? _scan?.serialNumber?.value,
  );
  late final _notes = TextEditingController(text: _initial?.notes);
  late Currency _currency = currencyOf(
    _initial?.currency ?? _scan?.currency?.value ?? 'JOD',
  );
  late final _price = TextEditingController(
    text: switch (_initial?.price ?? _scan?.price?.value) {
      final price? => formatAmount(price, _currency, grouped: false),
      null => null,
    },
  );
  final _dateText = TextEditingController();
  late ProductCategory _category =
      _initial?.category ?? _scan?.category?.value ?? ProductCategory.other;
  late CalendarDate? _date =
      _initial?.purchaseDate ?? _scan?.purchaseDate?.value;
  late int? _months = _initial?.warrantyMonths ?? _scan?.warrantyMonths?.value;

  late final _unsure = {
    for (final (field, value) in [
      (_Field.name, _scan?.name),
      (_Field.category, _scan?.category),
      (_Field.store, _scan?.store),
      (_Field.price, _scan?.price),
      (_Field.purchaseDate, _scan?.purchaseDate),
      (_Field.warranty, _scan?.warrantyMonths),
      (_Field.serial, _scan?.serialNumber),
    ])
      if (value != null && !value.sure) field,
  };

  /// The saved image, until it is replaced or removed.
  late String? _savedImage = _initial?.receiptImage;
  late Uint8List? _newImage = widget.image;

  late bool _changed = _scan != null || widget.image != null;
  bool _saving = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showDate();
  }

  @override
  void dispose() {
    for (final field in [_name, _store, _serial, _notes, _price, _dateText]) {
      field.dispose();
    }
    super.dispose();
  }

  void _showDate() => _dateText.text = switch (_date) {
    final date? => formatDate(date, AppLocalizations.of(context)),
    null => '',
  };

  /// Once the user has touched a field, it no longer needs a check.
  void _change(VoidCallback change, [_Field? field]) => setState(() {
    change();
    _changed = true;
    _unsure.remove(field);
  });

  Widget? _check(_Field field) =>
      _unsure.contains(field) ? const CheckNote() : null;

  Future<void> _changeImage() async {
    final choice = await showPhotoSheet(
      context,
      ref,
      canRemove: _newImage != null || _savedImage != null,
      receipt: true,
    );
    if (choice == null || !mounted) return;
    _change(() {
      _newImage = choice.photo;
      _savedImage = null;
    });
  }

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final current = _date ?? today;
    // A product from another device may have a later date than this phone.
    final last = current.compareTo(today) > 0 ? current : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.at(0),
      firstDate: DateTime(1970),
      lastDate: last.at(0),
    );
    if (picked == null || !mounted) return;
    _change(
      () => _date = CalendarDate.fromDateTime(picked),
      _Field.purchaseDate,
    );
    _showDate();
  }

  static String? _optional(TextEditingController field) {
    final value = field.text.trim();
    return value.isEmpty ? null : value;
  }

  Future<void> _save() async {
    final repository = ref.read(productRepositoryProvider);
    if (_saving || !_form.currentState!.validate() || repository == null) {
      return;
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    final now = ref.read(clockProvider)();
    final files = ref.read(receiptFilesProvider);
    var product = Product(
      id: _initial?.id ?? const Uuid().v4(),
      name: _name.text.trim(),
      category: _category,
      store: _optional(_store),
      price: parsePrice(_price.text, _currency),
      currency: _currency.code,
      purchaseDate: _date!,
      warrantyMonths: _months!,
      serialNumber: _optional(_serial),
      notes: _optional(_notes),
      receiptImage: _savedImage,
      createdAt: _initial?.createdAt ?? now,
    );
    try {
      if (_newImage case final image?) {
        product = product.copyWith(receiptImage: await files.save(image));
      }
      await repository.save(product, original: _initial);
    } on Exception {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    if (!mounted) return;
    unawaited(
      ref.read(reminderControllerProvider.notifier).askPermissionFor(product),
    );
    ref.read(justSavedProvider.notifier).set(product.id);
    context.go(Routes.product(product.id));
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.discardTitle),
        content: Text(l10n.discardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discardAction),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepEditing),
          ),
        ],
      ),
    );
    if (!mounted || !(discard ?? false)) return;
    final id = _initial?.id;
    context.go(id == null ? Routes.home : Routes.product(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: 24);
    final date = _date;
    final months = _months;

    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmDiscard());
      },
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: _printed(
                      context,
                      Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            Panel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (_scan case final scan?) ...[
                                    Text(
                                      scan.isEmpty
                                          ? l10n.scanNothing
                                          : scan.sample
                                          ? l10n.scanSample
                                          : l10n.scanReview,
                                      style: text.bodyLarge,
                                    ),
                                    gap,
                                  ],
                                  if (_newImage case final image?)
                                    ReceiptThumbnail(image)
                                  else if (_savedImage case final name?)
                                    SavedReceipt(name),
                                  TextButton.icon(
                                    onPressed: _changeImage,
                                    icon: const Icon(
                                      Icons.receipt_long_outlined,
                                    ),
                                    label: Text(
                                      _newImage == null && _savedImage == null
                                          ? l10n.receiptAdd
                                          : l10n.receiptChange,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _TextInput(
                                    controller: _name,
                                    label: l10n.nameLabel,
                                    hint: l10n.nameHint,
                                    helper: _check(_Field.name),
                                    maxLength: 120,
                                    onChanged: () =>
                                        _change(() {}, _Field.name),
                                    validator: (value) =>
                                        (value ?? '').trim().isEmpty
                                        ? l10n.nameRequired
                                        : null,
                                  ),
                                  gap,
                                  DropdownButtonFormField<ProductCategory>(
                                    initialValue: _category,
                                    isExpanded: true,
                                    // Lets large text grow instead of being cut off.
                                    itemHeight: null,
                                    decoration: InputDecoration(
                                      labelText: l10n.categoryLabel,
                                      helper: _check(_Field.category),
                                    ),
                                    items: [
                                      for (final category
                                          in ProductCategory.values)
                                        DropdownMenuItem(
                                          value: category,
                                          child: Text(category.label(l10n)),
                                        ),
                                    ],
                                    onChanged: (value) => _change(
                                      () => _category = value ?? _category,
                                      _Field.category,
                                    ),
                                  ),
                                  gap,
                                  TextFormField(
                                    controller: _dateText,
                                    readOnly: true,
                                    onTap: _pickDate,
                                    validator: (_) => _date == null
                                        ? l10n.purchaseDateRequired
                                        : null,
                                    decoration: InputDecoration(
                                      labelText: l10n.purchaseDateLabel,
                                      hintText: l10n.purchaseDateHint,
                                      helper: _check(_Field.purchaseDate),
                                      suffixIcon: const Icon(
                                        Icons.calendar_today_outlined,
                                      ),
                                    ),
                                  ),
                                  gap,
                                  WarrantyField(
                                    initial: months,
                                    helper: _check(_Field.warranty),
                                    onChanged: (value) => _change(
                                      () => _months = value,
                                      _Field.warranty,
                                    ),
                                  ),
                                  if (date != null && months != null) ...[
                                    const SizedBox(height: 12),
                                    Text(
                                      l10n.warrantyEndsOn(
                                        isolate(
                                          formatDate(
                                            date.addMonths(months),
                                            l10n,
                                          ),
                                        ),
                                      ),
                                      style: text.bodyLarge!.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Panel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.moreDetails,
                                    style: text.titleMedium,
                                  ),
                                  gap,
                                  _TextInput(
                                    controller: _store,
                                    label: l10n.storeLabel,
                                    helper: _check(_Field.store),
                                    maxLength: 120,
                                    onChanged: () =>
                                        _change(() {}, _Field.store),
                                  ),
                                  gap,
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: _TextInput(
                                          controller: _price,
                                          label: l10n.priceLabel,
                                          helper: _check(_Field.price),
                                          maxLength: 24,
                                          ltr: true,
                                          keyboard:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          onChanged: () =>
                                              _change(() {}, _Field.price),
                                          validator: (value) =>
                                              (value ?? '').trim().isEmpty ||
                                                  parsePrice(
                                                        value!,
                                                        _currency,
                                                      ) !=
                                                      null
                                              ? null
                                              : l10n.priceInvalid,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        flex: 2,
                                        child: DropdownButtonFormField<String>(
                                          initialValue: _currency.code,
                                          isExpanded: true,
                                          itemHeight: null,
                                          decoration: InputDecoration(
                                            labelText: l10n.currencyLabel,
                                          ),
                                          items: [
                                            for (final code in {
                                              _currency.code,
                                              for (final currency in currencies)
                                                currency.code,
                                            }.toList()..sort())
                                              DropdownMenuItem(
                                                value: code,
                                                child: Text(code),
                                              ),
                                          ],
                                          onChanged: (code) => _change(
                                            () => _currency = currencyOf(
                                              code ?? _currency.code,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  gap,
                                  _TextInput(
                                    controller: _serial,
                                    label: l10n.serialLabel,
                                    helper: _check(_Field.serial),
                                    maxLength: 120,
                                    ltr: true,
                                    onChanged: () =>
                                        _change(() {}, _Field.serial),
                                  ),
                                  gap,
                                  _TextInput(
                                    controller: _notes,
                                    label: l10n.notesLabel,
                                    maxLength: 2000,
                                    multiline: true,
                                    onChanged: () => _change(() {}),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          ActionBar(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_failed) ...[
                  ErrorNotice(l10n.errorSave),
                  const SizedBox(height: 12),
                ],
                PressScale(
                  child: FilledButton(onPressed: _save, child: Text(l10n.save)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Only what was read from a receipt is printed.
  Widget _printed(BuildContext context, Widget form) => _scan == null
      ? form
      : Printing(paper: context.colors.background, child: form);
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.controller,
    required this.label,
    required this.maxLength,
    required this.onChanged,
    this.hint,
    this.helper,
    this.validator,
    this.keyboard,
    this.ltr = false,
    this.multiline = false,
  });

  final TextEditingController controller;
  final String label;
  final int maxLength;
  final VoidCallback onChanged;
  final String? hint;
  final Widget? helper;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboard;

  /// For numbers and codes.
  final bool ltr;
  final bool multiline;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    textDirection: ltr ? TextDirection.ltr : null,
    textAlign: ltr ? ltrAlign(context) : TextAlign.start,
    keyboardType: multiline ? TextInputType.multiline : keyboard,
    textInputAction: multiline ? TextInputAction.newline : TextInputAction.next,
    autocorrect: !ltr,
    minLines: multiline ? 3 : null,
    maxLines: multiline ? 8 : 1,
    inputFormatters: [LengthLimitingTextInputFormatter(maxLength)],
    onChanged: (_) => onChanged(),
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      helper: helper,
    ),
  );
}
