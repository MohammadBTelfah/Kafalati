import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/receipt_files.dart';
import '../../scan/data/receipt_api.dart';
import '../data/sync_api.dart';
import '../data/sync_store.dart';

class SyncState {
  const SyncState({
    this.running = false,
    this.ready = false,
    this.pending = 0,
    this.error,
  });

  final bool running;

  /// The products of this account have been loaded on this phone at least once.
  final bool ready;

  /// Changes that are only on this phone.
  final int pending;

  /// The code of the last failure. Null after a complete sync.
  final String? error;

  SyncState copyWith({
    bool? running,
    bool? ready,
    int? pending,
    String? Function()? error,
  }) => SyncState(
    running: running ?? this.running,
    ready: ready ?? this.ready,
    pending: pending ?? this.pending,
    error: error == null ? this.error : error(),
  );
}

/// How long to wait after a number of failures in a row: 2 s, 4 s, up to 5 minutes. The random
/// part keeps many phones from returning at the same moment.
final retryDelayProvider = Provider<Duration? Function(int failures)>((ref) {
  final random = Random();
  return (failures) {
    final seconds = min(300, 1 << min(failures, 9));
    return Duration(
      milliseconds: (seconds * 1000 * (0.75 + random.nextDouble() / 2)).round(),
    );
  };
});

/// Sends changes to the server and fetches what other devices changed. Runs when the app
/// opens or returns to the screen, after every change, and again after a failure.
class SyncController extends Notifier<SyncState> {
  CancelToken _cancel = CancelToken();
  Future<void>? _current;
  bool _again = false;
  int _failures = 0;
  Timer? _retry;

  @override
  SyncState build() {
    final store = ref.watch(syncStoreProvider);
    final cancel = _cancel = CancelToken();
    _current = null;
    _again = false;
    _failures = 0;
    ref.onDispose(() {
      cancel.cancel();
      _retry?.cancel();
    });
    if (store == null) return const SyncState();

    final lifecycle = AppLifecycleListener(onResume: sync);
    final pending = store.watchPending().listen((count) {
      final more = count > state.pending;
      state = state.copyWith(pending: count);
      if (more) unawaited(sync());
    }, onError: (Object error) => debugPrint('Sync cannot read: $error'));
    ref.onDispose(() {
      lifecycle.dispose();
      unawaited(pending.cancel());
    });
    // After build, because the state cannot change before it has a first value.
    scheduleMicrotask(() {
      if (!cancel.isCancelled) unawaited(sync());
    });
    return const SyncState(running: true);
  }

  /// Completes when everything is sent and fetched, or when that failed.
  Future<void> sync() {
    final store = ref.read(syncStoreProvider);
    if (store == null || _cancel.isCancelled) return Future.value();
    if (_current case final current?) {
      _again = true;
      return current;
    }
    _retry?.cancel();
    final cancel = _cancel;
    final run = _run(store, cancel);
    _current = run;
    return run.whenComplete(() {
      if (identical(_current, run)) _current = null;
    });
  }

  /// For logging out. After this, nothing is written to the phone any more.
  Future<void> stop() async {
    _cancel.cancel();
    _retry?.cancel();
    await _current;
  }

  Future<void> _run(SyncStore store, CancelToken cancel) async {
    String? error;
    try {
      final ready = await store.cursor() != null;
      if (cancel.isCancelled) return;
      state = state.copyWith(running: true, ready: ready);
      do {
        _again = false;
        await _push(store, cancel);
        await _pull(store, cancel);
        if (cancel.isCancelled) return;
        state = state.copyWith(ready: true);
        await _uploadImages(store, cancel);
        await _push(store, cancel);
        await _downloadImages(store, cancel);
      } while (_again && !cancel.isCancelled);
    } on ApiException catch (exception) {
      error = exception.code;
      // Without a session there is nothing to try. Signing in starts again.
      if (exception.status == 401) cancel.cancel();
    } catch (exception) {
      // Also an answer in a form this version does not know.
      error = ApiException.unknown;
      debugPrint('Sync failed: ${exception.runtimeType}');
    }
    if (cancel.isCancelled) return;
    state = state.copyWith(running: false, error: () => error);
    if (error == null) {
      _failures = 0;
      return;
    }
    _failures++;
    final delay = ref.read(retryDelayProvider)(_failures);
    if (delay != null) _retry = Timer(delay, () => unawaited(sync()));
  }

  Future<void> _push(SyncStore store, CancelToken cancel) async {
    final api = ref.read(syncApiProvider);
    while (!cancel.isCancelled) {
      final operations = await store.nextOperations();
      if (operations.isEmpty || cancel.isCancelled) return;
      final results = await api.push(operations, cancel);
      if (cancel.isCancelled) return;
      if (results.isEmpty) throw const ApiException(ApiException.unknown);
      await store.applyResults(operations, results);
    }
  }

  Future<void> _pull(SyncStore store, CancelToken cancel) async {
    final api = ref.read(syncApiProvider);
    var cursor = await store.cursor() ?? 0;
    var hasMore = true;
    while (hasMore && !cancel.isCancelled) {
      final page = await api.pull(cursor, cancel);
      if (cancel.isCancelled) return;
      await store.applyChanges(page.changes, page.cursor);
      cursor = page.cursor;
      hasMore = page.hasMore;
    }
  }

  Future<void> _uploadImages(SyncStore store, CancelToken cancel) async {
    final api = ref.read(receiptApiProvider);
    final files = ref.read(receiptFilesProvider);
    while (!cancel.isCancelled) {
      final row = await store.nextUpload();
      if (row == null || cancel.isCancelled) return;
      final image = await files.read(row.receiptImage!);
      if (cancel.isCancelled) return;
      if (image == null) {
        await store.giveUpUpload(row);
        continue;
      }
      try {
        final key = await api.upload(image, cancel);
        if (!cancel.isCancelled) await store.setUploaded(row, key);
      } on ApiException catch (error) {
        // The file is not an image the server takes, so trying again would never help.
        if (error.code != 'INVALID_PHOTO') rethrow;
        await store.giveUpUpload(row);
      }
    }
  }

  Future<void> _downloadImages(SyncStore store, CancelToken cancel) async {
    final api = ref.read(receiptApiProvider);
    final files = ref.read(receiptFilesProvider);
    for (final row in await store.missingImages()) {
      if (cancel.isCancelled) return;
      try {
        final image = await api.download(row.receiptImageKey!, cancel);
        if (cancel.isCancelled) return;
        await store.setDownloaded(row, await files.save(image));
      } on ApiException catch (error) {
        // One lost image must not hold back the others.
        if (error.status != 404) rethrow;
      }
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(
  SyncController.new,
);
