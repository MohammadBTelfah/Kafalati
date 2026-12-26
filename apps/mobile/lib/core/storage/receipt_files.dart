import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Receipt images in the app's private folder. The database stores only their names, because
/// the full path changes when iOS updates the app.
class ReceiptFiles {
  ReceiptFiles(this._root);

  final Future<Directory> Function() _root;

  late final Future<Directory> _folder = _root().then(
    (root) => Directory(p.join(root.path, 'receipts')).create(recursive: true),
  );

  Future<File> _file(String name) async =>
      File(p.join((await _folder).path, p.basename(name)));

  /// Returns the name of the new file.
  Future<String> save(Uint8List image) async {
    final name = const Uuid().v4();
    await (await _file(name)).writeAsBytes(image, flush: true);
    return name;
  }

  /// Null when the file is gone.
  Future<Uint8List?> read(String name) async {
    final file = await _file(name);
    return await file.exists() ? file.readAsBytes() : null;
  }

  /// Deletes every image that no product uses any more.
  Future<void> deleteExcept(
    Set<String> used, {
    Duration olderThan = Duration.zero,
  }) async {
    final limit = DateTime.now().subtract(olderThan);
    await for (final file in (await _folder).list()) {
      if (used.contains(p.basename(file.path))) continue;
      if ((await file.stat()).modified.isAfter(limit)) continue;
      await file.delete();
    }
  }
}

final receiptFilesProvider = Provider<ReceiptFiles>(
  (ref) => ReceiptFiles(getApplicationDocumentsDirectory),
);

final receiptImageProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>(
      (ref, name) => ref.watch(receiptFilesProvider).read(name),
      retry: (_, _) => null,
    );
