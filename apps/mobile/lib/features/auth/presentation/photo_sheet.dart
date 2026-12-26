import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/media/photo_picker.dart';
import '../../../l10n/app_localizations.dart';

/// A null [photo] means the user wants to remove the current one.
class PhotoChoice {
  const PhotoChoice(this.photo);

  final Uint8List? photo;
}

/// Asks for a new photo. Returns null when nothing should change.
Future<PhotoChoice?> showPhotoSheet(
  BuildContext context,
  WidgetRef ref, {
  required bool canRemove,
  bool receipt = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final picker = ref.read(photoPickerProvider);
  final action = await showModalBottomSheet<Future<PhotoChoice?> Function()>(
    context: context,
    // Above the bar at the bottom and its messages.
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) {
      Widget option(
        IconData icon,
        String label,
        Future<PhotoChoice?> Function() action,
      ) => ListTile(
        leading: Icon(icon),
        title: Text(label),
        onTap: () => Navigator.pop(context, action),
      );
      Future<PhotoChoice?> pick(PhotoSource source) async {
        final photo = receipt
            ? await picker.pickReceipt(source)
            : await picker.pick(source);
        return photo == null ? null : PhotoChoice(photo);
      }

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              option(
                Icons.photo_library_outlined,
                l10n.photoGallery,
                () => pick(PhotoSource.gallery),
              ),
              option(
                Icons.photo_camera_outlined,
                l10n.photoCamera,
                () => pick(PhotoSource.camera),
              ),
              if (canRemove)
                option(
                  Icons.delete_outline,
                  l10n.photoRemove,
                  () async => const PhotoChoice(null),
                ),
            ],
          ),
        ),
      );
    },
  );
  try {
    return await action?.call();
  } on PhotoAccessException {
    messenger.showSnackBar(SnackBar(content: Text(l10n.photoAccessDenied)));
    return null;
  }
}
