import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum PhotoSource { camera, gallery }

/// The camera or gallery could not open, usually because the permission was refused.
class PhotoAccessException implements Exception {
  const PhotoAccessException();
}

class PhotoPicker {
  const PhotoPicker(this._picker);

  final ImagePicker _picker;

  /// A photo small enough to upload quickly, or null when the user changes their mind.
  Future<Uint8List?> pick(PhotoSource source) =>
      _pick(source, side: 1024, camera: CameraDevice.front);

  /// Larger, because small print must stay readable.
  Future<Uint8List?> pickReceipt(PhotoSource source) =>
      _pick(source, side: 2400, camera: CameraDevice.rear);

  Future<Uint8List?> _pick(
    PhotoSource source, {
    required double side,
    required CameraDevice camera,
  }) async {
    try {
      final file = await _picker.pickImage(
        source: switch (source) {
          PhotoSource.camera => ImageSource.camera,
          PhotoSource.gallery => ImageSource.gallery,
        },
        preferredCameraDevice: camera,
        maxWidth: side,
        maxHeight: side,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      return await file?.readAsBytes();
    } on PlatformException {
      throw const PhotoAccessException();
    } finally {
      await deleteCopies();
    }
  }

  /// The camera and the gallery leave copies in the temporary folder, which would stay there
  /// even after logging out.
  Future<void> deleteCopies() async =>
      deleteImagesIn(await getTemporaryDirectory());
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => PhotoPicker(ImagePicker()),
);

/// Leaves other files alone, because the database keeps temporary files there too.
Future<void> deleteImagesIn(Directory folder) async {
  const images = {'.jpg', '.jpeg', '.png', '.webp', '.heic', '.heif', '.gif'};
  try {
    await for (final file in folder.list(recursive: true)) {
      if (file is File &&
          images.contains(p.extension(file.path).toLowerCase())) {
        await file.delete();
      }
    }
  } on FileSystemException catch (error) {
    debugPrint('Temporary images were not deleted: ${error.osError}');
  }
}
