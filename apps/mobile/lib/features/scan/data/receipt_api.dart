import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_config.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/scan_result.dart';

class ReceiptApi {
  const ReceiptApi(this._api, this._storage);

  final Dio _api;

  /// Without the user's token, because the image goes to another company's server.
  final Dio _storage;

  /// Uploads the image, reads it, and leaves no copy on the server.
  Future<ScanResult> scan(Uint8List image, CancelToken cancel) =>
      guardApi(() async {
        final key = await upload(image, cancel);
        final result = await _api.post<Map<String, dynamic>>(
          '/v1/receipts/scan',
          data: {'imageKey': key},
          cancelToken: cancel,
          options: Options(receiveTimeout: const Duration(seconds: 60)),
        );
        return ScanResult.fromJson(result.data!);
      });

  /// Returns the image's key. The server deletes it later unless a product uses it.
  Future<String> upload(Uint8List image, CancelToken cancel) =>
      guardApi(() async {
        final signed = (await _api.post<Map<String, dynamic>>(
          '/v1/uploads/sign',
          cancelToken: cancel,
        )).data!;
        await _send(signed, image, cancel);
        return signed['imageKey'] as String;
      });

  Future<Uint8List> download(String key, CancelToken cancel) =>
      guardApi(() async {
        final link = await _api.post<Map<String, dynamic>>(
          '/v1/receipts/link',
          data: {'imageKey': key},
          cancelToken: cancel,
        );
        final image = await _storage.get<List<int>>(
          link.data!['url'] as String,
          cancelToken: cancel,
          options: Options(
            responseType: ResponseType.bytes,
            receiveTimeout: const Duration(seconds: 60),
          ),
        );
        return Uint8List.fromList(image.data!);
      });

  Future<void> _send(
    Map<String, dynamic> signed,
    Uint8List image,
    CancelToken cancel,
  ) async {
    final form = FormData.fromMap({
      ...signed['fields'] as Map<String, dynamic>,
      'file': MultipartFile.fromBytes(image, filename: 'receipt'),
    });
    try {
      await _storage.post<void>(
        signed['url'] as String,
        data: form,
        cancelToken: cancel,
        options: Options(sendTimeout: const Duration(seconds: 60)),
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 400) {
        throw const ApiException('INVALID_PHOTO', status: 400);
      }
      rethrow;
    }
  }
}

final receiptApiProvider = Provider<ReceiptApi>(
  (ref) => ReceiptApi(
    ref.watch(authorizedDioProvider),
    ref.watch(publicDioProvider),
  ),
);
