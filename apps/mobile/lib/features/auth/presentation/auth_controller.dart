import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../data/auth_providers.dart';
import '../data/auth_repository.dart';
import '../domain/session.dart';

sealed class AuthState {
  const AuthState();
}

class SignedOut extends AuthState {
  const SignedOut({this.expired = false});

  /// The server ended the session, so the login screen explains why it appeared.
  final bool expired;
}

class SignedIn extends AuthState {
  const SignedIn(this.user, {this.photoFailed = false});

  final User user;

  /// The account was created, but its photo did not reach the server.
  final bool photoFailed;
}

class AuthController extends AsyncNotifier<AuthState> {
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.onExpired.listen(
      (_) => state = const AsyncData(SignedOut(expired: true)),
    );
    ref.onDispose(subscription.cancel);

    final session = await repository.restore();
    if (session == null) return const SignedOut();
    // The app opens at once, also offline. The check finds a session that ended elsewhere.
    unawaited(_checkSession());
    return SignedIn(session.user);
  }

  Future<void> login(String email, String password) async {
    final session = await _repository.login(email, password);
    state = AsyncData(SignedIn(session.user));
  }

  /// A photo that fails to upload never undoes the registration. It can be added later.
  Future<void> register(Registration registration, {Uint8List? photo}) async {
    final session = await _repository.register(registration);
    if (photo == null) {
      state = AsyncData(SignedIn(session.user));
      return;
    }
    try {
      await setPhoto(photo);
    } on ApiException {
      state = _repository.session == null
          ? const AsyncData(SignedOut(expired: true))
          : AsyncData(SignedIn(session.user, photoFailed: true));
    }
  }

  Future<void> setPhoto(Uint8List photo) async =>
      _setUser(await ref.read(profileApiProvider).uploadPhoto(photo));

  Future<void> updateProfile({
    required String fullName,
    required String phone,
  }) async => _setUser(
    await ref.read(profileApiProvider).update(fullName: fullName, phone: phone),
  );

  Future<void> changePassword(String current, String next) =>
      ref.read(profileApiProvider).changePassword(current, next);

  Future<void> removePhoto() async {
    await ref.read(profileApiProvider).deletePhoto();
    final user = _repository.session?.user;
    if (user != null) await _setUser(user.copyWith(photoVersion: null));
  }

  Future<void> _setUser(User user) async {
    await _repository.updateUser(user);
    // The user may have logged out while waiting.
    if (_repository.session?.user == user) state = AsyncData(SignedIn(user));
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AsyncData(SignedOut());
  }

  Future<void> _checkSession() async {
    try {
      await _setUser(await ref.read(profileApiProvider).me());
    } on Exception {
      // A rejected session arrives through onExpired. Anything else can wait.
    }
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AuthState>(
  AuthController.new,
);

/// Null while nobody is signed in.
final signedInUserIdProvider = Provider<String?>(
  (ref) => ref.watch(
    authControllerProvider.select(
      (auth) => switch (auth.value) {
        SignedIn(:final user) => user.id,
        _ => null,
      },
    ),
  ),
);
