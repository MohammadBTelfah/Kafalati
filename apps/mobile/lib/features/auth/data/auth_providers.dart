import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_config.dart';
import '../../../core/storage/secure_storage.dart';
import 'auth_api.dart';
import 'auth_interceptor.dart';
import 'auth_repository.dart';
import 'profile_api.dart';
import 'session_store.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final repository = AuthRepository(
    AuthApi(ref.watch(publicDioProvider)),
    SessionStore(ref.watch(secureStorageProvider)),
  );
  ref.onDispose(repository.dispose);
  return repository;
});

/// For every call made as the signed-in user.
final authorizedDioProvider = Provider<Dio>((ref) {
  final publicDio = ref.watch(publicDioProvider);
  // Shares the connection pool, but not the interceptors.
  return publicDio.clone(interceptors: Interceptors())
    ..interceptors.add(
      AuthInterceptor(ref.watch(authRepositoryProvider), publicDio),
    );
});

final profileApiProvider = Provider<ProfileApi>(
  (ref) => ProfileApi(ref.watch(authorizedDioProvider)),
);
