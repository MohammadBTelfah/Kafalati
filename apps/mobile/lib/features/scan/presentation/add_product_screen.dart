import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/media/photo_picker.dart';
import '../../../core/motion/motion.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/error_notice.dart';
import '../../../core/widgets/receipt_paper.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_fields.dart';
import '../../products/presentation/product_form.dart';
import '../data/receipt_api.dart';
import '../domain/scan_result.dart';
import 'receipt_image.dart';
import 'scan_line.dart';
import 'viewfinder.dart';

/// Photographs a receipt, reads it, and opens the form for review. Writing everything by hand
/// is possible at every step.
class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  Uint8List? _image;
  ScanResult? _result;
  ApiException? _error;
  bool _accessDenied = false;

  /// The form is open.
  bool _writing = false;
  CancelToken? _scan;

  @override
  void dispose() {
    _scan?.cancel();
    super.dispose();
  }

  Future<void> _pick(PhotoSource source) async {
    setState(() => _accessDenied = false);
    try {
      final image = await ref.read(photoPickerProvider).pickReceipt(source);
      if (image == null || !mounted) return;
      _image = image;
      await _read();
    } on PhotoAccessException {
      if (mounted) setState(() => _accessDenied = true);
    }
  }

  Future<void> _read() async {
    final scan = _scan = CancelToken();
    setState(() => _error = null);
    try {
      final result = await ref.read(receiptApiProvider).scan(_image!, scan);
      if (!mounted || scan.isCancelled) return;
      setState(() {
        _result = result;
        _writing = true;
      });
    } on ApiException catch (error) {
      if (!mounted || scan.isCancelled) return;
      setState(() => _error = error);
    }
  }

  void _write() {
    _scan?.cancel();
    setState(() => _writing = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final image = _image;
    return Scaffold(
      appBar: AppBar(
        title: Text(_result == null ? l10n.addProduct : l10n.reviewTitle),
      ),
      body: _writing
          ? ProductForm(image: image, scan: _result)
          : SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: image == null
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _choose(l10n),
                          )
                        : Panel(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: _reading(l10n, image),
                            ),
                          ),
                  ),
                ),
              ),
            ),
    );
  }

  List<Widget> _choose(AppLocalizations l10n) {
    final text = Theme.of(context).textTheme;
    return [
      const Center(child: Viewfinder()),
      const SizedBox(height: 32),
      Text(
        l10n.scanTitle,
        textAlign: TextAlign.center,
        style: text.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(l10n.scanBody, textAlign: TextAlign.center, style: text.bodyMedium),
      const SizedBox(height: 28),
      if (_accessDenied) ...[
        ErrorNotice(l10n.photoAccessDenied),
        const SizedBox(height: 16),
      ],
      FilledButton.icon(
        onPressed: () => _pick(PhotoSource.camera),
        icon: const Icon(Icons.photo_camera_outlined),
        label: Text(l10n.scanCamera),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => _pick(PhotoSource.gallery),
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(l10n.photoGallery),
      ),
      const SizedBox(height: 12),
      TextButton(onPressed: _write, child: Text(l10n.scanManual)),
    ];
  }

  List<Widget> _reading(AppLocalizations l10n, Uint8List image) => [
    if (_error == null && !reduceMotion(context))
      ScanLine(child: ReceiptThumbnail(image))
    else
      ReceiptThumbnail(image),
    const SizedBox(height: 20),
    if (_error case final error?) ...[
      ErrorNotice(apiErrorMessage(error, l10n)),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: () => unawaited(_read()),
        child: Text(l10n.retry),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: () => setState(() => _image = null),
        child: Text(l10n.scanOtherImage),
      ),
    ] else ...[
      Semantics(
        liveRegion: true,
        child: Text(
          l10n.scanReading,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      if (reduceMotion(context)) ...const [
        SizedBox(height: 16),
        LinearProgressIndicator(),
      ],
    ],
    const SizedBox(height: 12),
    // The image is kept, only the reading is skipped.
    TextButton(onPressed: _write, child: Text(l10n.scanManual)),
  ];
}
