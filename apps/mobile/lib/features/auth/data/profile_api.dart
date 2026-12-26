import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/session.dart';

/// The signed-in user's own profile.
class ProfileApi {
  const ProfileApi(this._dio);

  static const _photo = '/v1/me/photo';
  final Dio _dio;

  Future<User> me() => guardApi(() async {
    final response = await _dio.get<Map<String, dynamic>>('/v1/me');
    return User.fromJson(response.data!);
  });

  Future<User> update({required String fullName, required String phone}) =>
      guardApi(() async {
        final response = await _dio.patch<Map<String, dynamic>>(
          '/v1/me',
          data: {'fullName': fullName, 'phone': phone},
        );
        return User.fromJson(response.data!);
      });

  /// The server signs out every other device.
  Future<void> changePassword(String current, String next) => guardApi(
    () => _dio.post<void>(
      '/v1/auth/password',
      data: {'currentPassword': current, 'newPassword': next},
    ),
  );

  /// Also deletes the photo, the products and their images.
  Future<void> deleteAccount() => guardApi(() => _dio.delete<void>('/v1/me'));

  Future<User> uploadPhoto(Uint8List photo) => guardApi(() async {
    final response = await _dio.put<Map<String, dynamic>>(
      _photo,
      data: photo,
      options: Options(contentType: _isPng(photo) ? 'image/png' : 'image/jpeg'),
    );
    return User.fromJson(response.data!);
  });

  Future<Uint8List> photo() => guardApi(() async {
    final response = await _dio.get<List<int>>(
      _photo,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  });

  Future<void> deletePhoto() => guardApi(() => _dio.delete<void>(_photo));

  /// The photo picker only produces these two formats.
  bool _isPng(Uint8List file) => file.isNotEmpty && file.first == 0x89;
}
