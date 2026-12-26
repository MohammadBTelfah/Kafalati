import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set with `--dart-define=API_BASE_URL=...`. The default is the host machine as seen
/// from the Android emulator.
const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: kReleaseMode ? '' : 'http://10.0.2.2:4000',
);

final apiBaseUrlProvider = Provider<String>((ref) {
  if (kReleaseMode && !_baseUrl.startsWith('https://')) {
    throw StateError('Release builds need an https API_BASE_URL');
  }
  return _baseUrl;
});

Dio createDio(String baseUrl) => Dio(
  BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 20),
    contentType: Headers.jsonContentType,
  ),
);

/// For calls that need no signed-in user.
final publicDioProvider = Provider<Dio>(
  (ref) => createDio(ref.watch(apiBaseUrlProvider)),
);
