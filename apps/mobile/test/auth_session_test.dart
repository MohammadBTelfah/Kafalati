import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kafalati/core/network/api_exception.dart';
import 'package:kafalati/core/storage/secure_storage.dart';
import 'package:kafalati/features/auth/data/auth_providers.dart';
import 'package:kafalati/features/auth/presentation/auth_controller.dart';

import 'fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeApi api;
  setUp(() => api = FakeApi());

  int count(String path) => api.requests.where((p) => p == path).length;

  test('requests that fail together share one refresh', () async {
    final container = createContainer(api);
    final repository = container.read(authRepositoryProvider);
    final dio = container.read(authorizedDioProvider);
    await repository.login(email, password);

    api.accessExpired = true;
    final responses = await Future.wait([
      for (var i = 0; i < 4; i++) dio.get<Object>('/v1/products'),
    ]);

    expect(responses.map((r) => r.statusCode), everyElement(200));
    expect(count('/v1/auth/refresh'), 1);
    expect(repository.session?.tokens.refreshToken, 'refresh-2');
    // The rotated token must survive a restart, because the old one is now dangerous.
    expect((await repository.restore())?.tokens.refreshToken, 'refresh-2');
  });

  test('losing the connection during a refresh keeps the session', () async {
    final container = createContainer(api);
    final repository = container.read(authRepositoryProvider);
    await repository.login(email, password);
    api.offline = true;

    final refresh = repository.refresh('access-1');
    await expectLater(
      refresh,
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', ApiException.offline),
      ),
    );
    expect(repository.session, isNotNull);
  });

  test('a session ended by the server signs the user out', () async {
    final container = createContainer(api);
    final repository = container.read(authRepositoryProvider);
    await repository.login(email, password);
    final expired = expectLater(repository.onExpired, emits(null));

    api.endSession();
    await expectLater(
      container.read(authorizedDioProvider).get<Object>('/v1/products'),
      throwsA(isA<DioException>()),
    );
    await expired;
    expect(repository.session, isNull);
    expect(await repository.restore(), isNull);
  });

  test('logout during a refresh does not bring the session back', () async {
    final container = createContainer(api);
    final repository = container.read(authRepositoryProvider);
    await repository.login(email, password);

    final refresh = expectLater(
      repository.refresh('access-1'),
      throwsA(isA<ApiException>()),
    );
    await repository.logout();
    await refresh;
    expect(repository.session, isNull);
    expect(await repository.restore(), isNull);
  });

  test('logout clears the phone even without a connection', () async {
    final container = createContainer(api);
    final controller = container.read(authControllerProvider.notifier);
    await container.read(authControllerProvider.future);
    await controller.login(email, password);
    api.offline = true;

    await controller.logout();
    final stored = await container.read(secureStorageProvider).readAll();
    expect(stored, isEmpty);
    expect(container.read(authControllerProvider).value, isA<SignedOut>());
  });

  test('unreadable saved data counts as signed out', () async {
    final container = createContainer(api, storage: {'session': '{broken'});
    final state = await container.read(authControllerProvider.future);
    expect(state, isA<SignedOut>());
  });
}
