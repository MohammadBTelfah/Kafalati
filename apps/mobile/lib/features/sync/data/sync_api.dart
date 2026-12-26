import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_providers.dart';

typedef Json = Map<String, dynamic>;

class SyncApi {
  const SyncApi(this._dio);

  final Dio _dio;

  /// One result for each operation, in the same order.
  Future<List<Json>> push(List<Json> operations, CancelToken cancel) =>
      guardApi(() async {
        final response = await _dio.post<Json>(
          '/v1/sync',
          data: {'operations': operations},
          cancelToken: cancel,
        );
        return (response.data!['results'] as List).cast<Json>();
      });

  Future<({List<Json> changes, int cursor, bool hasMore})> pull(
    int cursor,
    CancelToken cancel,
  ) => guardApi(() async {
    final response = await _dio.get<Json>(
      '/v1/sync',
      queryParameters: {'cursor': cursor},
      cancelToken: cancel,
    );
    final body = response.data!;
    return (
      changes: (body['changes'] as List).cast<Json>(),
      cursor: body['cursor'] as int,
      hasMore: body['hasMore'] as bool,
    );
  });
}

final syncApiProvider = Provider<SyncApi>(
  (ref) => SyncApi(ref.watch(authorizedDioProvider)),
);
