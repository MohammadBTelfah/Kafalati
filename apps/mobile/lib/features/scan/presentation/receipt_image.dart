import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/storage/receipt_files.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// The top of the receipt. A tap opens the whole image.
class ReceiptThumbnail extends StatelessWidget {
  const ReceiptThumbnail(this.image, {this.name, super.key});

  final Uint8List image;

  /// The file of a saved image. The same receipt then moves from page to page.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      button: true,
      label: l10n.receiptOpen,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(side: BorderSide(color: colors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => ReceiptViewer(image, name: name),
              ),
            ),
          ),
          child: Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              _ReceiptHero(
                tag: name ?? image,
                child: Image.memory(
                  image,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  // The full image has millions of pixels, which this small box does not need.
                  cacheWidth: 1080,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const _BrokenImage(),
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(6),
                color: colors.header,
                child: Icon(Icons.zoom_in, color: colors.onHeader),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrokenImage extends StatelessWidget {
  const _BrokenImage();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Text(
      AppLocalizations.of(context).receiptMissing,
      textAlign: TextAlign.center,
    ),
  );
}

/// The image of a saved product.
class SavedReceipt extends ConsumerWidget {
  const SavedReceipt(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(receiptImageProvider(name))) {
        AsyncData(value: final image?) => ReceiptThumbnail(image, name: name),
        AsyncLoading() => const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        ),
        _ => const _BrokenImage(),
      };
}

/// Moves the receipt between pages, unless the user wants less motion.
class _ReceiptHero extends StatelessWidget {
  const _ReceiptHero({required this.tag, required this.child});

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      reduceMotion(context) ? child : Hero(tag: tag, child: child);
}

/// A small picture for the list. Decoration only: the product's page has the real one.
class ReceiptPreview extends ConsumerWidget {
  const ReceiptPreview(this.name, {super.key});

  final String name;

  static const _size = Size(44, 56);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(receiptImageProvider(name)).value;
    return Container(
      width: _size.width,
      height: _size.height,
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
      ),
      child: image == null
          ? null
          : _ReceiptHero(
              tag: name,
              child: Image.memory(
                image,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                cacheWidth:
                    (_size.width * MediaQuery.devicePixelRatioOf(context))
                        .round(),
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
    );
  }
}

class ReceiptViewer extends StatefulWidget {
  const ReceiptViewer(this.image, {this.name, super.key});

  final Uint8List image;
  final String? name;

  @override
  State<ReceiptViewer> createState() => _ReceiptViewerState();
}

class _ReceiptViewerState extends State<ReceiptViewer> {
  static const _maxScale = 6.0;
  final _view = TransformationController();

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  /// Buttons do what pinching does, for people who cannot pinch.
  void _zoom(double factor) {
    final size = context.size!;
    final old = _view.value.getMaxScaleOnAxis();
    final scale = (old * factor).clamp(1.0, _maxScale);
    if (scale == 1) {
      _view.value = Matrix4.identity();
      return;
    }
    final center = size.center(Offset.zero);
    final fixed = _view.toScene(center);
    _view.value = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-fixed.dx, -fixed.dy, 0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.receiptImage),
        actions: [
          IconButton(
            tooltip: l10n.zoomOut,
            onPressed: () => _zoom(1 / 1.6),
            icon: const Icon(Icons.zoom_out),
          ),
          IconButton(
            tooltip: l10n.zoomIn,
            onPressed: () => _zoom(1.6),
            icon: const Icon(Icons.zoom_in),
          ),
        ],
      ),
      body: InteractiveViewer(
        transformationController: _view,
        maxScale: _maxScale,
        child: Center(
          child: _ReceiptHero(
            tag: widget.name ?? widget.image,
            child: Image.memory(
              widget.image,
              semanticLabel: l10n.receiptImage,
              errorBuilder: (_, _, _) => const _BrokenImage(),
            ),
          ),
        ),
      ),
    );
  }
}
