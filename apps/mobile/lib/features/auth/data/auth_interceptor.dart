import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'auth_repository.dart';

/// Adds the access token. When the API rejects it, refreshes once and repeats the request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._repository, this._retryDio);

  final AuthRepository _repository;

  /// Has no auth interceptor, so a second 401 cannot start a loop.
  final Dio _retryDio;

  static const _tokenKey = 'accessToken';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _repository.session?.tokens.accessToken;
    if (token != null) _authorize(options, token);
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final usedToken = options.extra[_tokenKey];
    if (err.response?.statusCode != 401 || usedToken is! String) {
      return handler.next(err);
    }
    try {
      final session = await _repository.refresh(usedToken);
      _authorize(options, session.tokens.accessToken);
      handler.resolve(await _retryDio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on ApiException catch (refreshError) {
      // Offline during the refresh: report that, not "signed out".
      handler.next(
        refreshError.status == null
            ? DioException.connectionError(
                requestOptions: options,
                reason: refreshError.code,
              )
            : err,
      );
    }
  }

  void _authorize(RequestOptions options, String token) {
    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_tokenKey] = token;
  }
}
