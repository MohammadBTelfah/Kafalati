import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/session.dart';

/// The auth endpoints that work without an access token.
class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<Session> login(String email, String password) =>
      _signIn('/v1/auth/login', {'email': email, 'password': password});

  Future<Session> register(Registration registration) =>
      _signIn('/v1/auth/register', {
        'fullName': registration.fullName,
        'phone': registration.phone,
        'email': registration.email,
        'password': registration.password,
      });

  Future<Session> _signIn(String path, Map<String, String> body) async =>
      Session.fromJson((await _post(path, body))!);

  Future<Tokens> refresh(String refreshToken) async {
    final json = await _post('/v1/auth/refresh', {
      'refreshToken': refreshToken,
    });
    return Tokens.fromJson(json!);
  }

  Future<void> logout(String refreshToken) =>
      _post('/v1/auth/logout', {'refreshToken': refreshToken});

  Future<Map<String, dynamic>?> _post(String path, Map<String, String> body) =>
      guardApi(() async {
        final response = await _dio.post<Map<String, dynamic>>(
          path,
          data: body,
        );
        return response.data;
      });
}
