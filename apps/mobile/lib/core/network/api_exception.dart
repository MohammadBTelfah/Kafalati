import 'package:dio/dio.dart';

/// The only error the network layer throws. [code] is the API's stable error code.
class ApiException implements Exception {
  const ApiException(this.code, {this.status});

  factory ApiException.from(DioException error) {
    final response = error.response;
    if (response == null) {
      return ApiException(switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => offline,
        _ => unknown,
      });
    }
    final code = switch (response.data) {
      {'error': {'code': final String code}} => code,
      _ => unknown,
    };
    return ApiException(code, status: response.statusCode);
  }

  static const offline = 'OFFLINE';
  static const unknown = 'UNKNOWN';

  final String code;
  final int? status;

  @override
  String toString() => 'ApiException($code, status: $status)';
}

/// Runs a Dio call and turns its errors into [ApiException].
Future<T> guardApi<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (error) {
    throw ApiException.from(error);
  }
}
