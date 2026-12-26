import 'dart:async';

import '../../../core/network/api_exception.dart';
import '../domain/session.dart';
import 'auth_api.dart';
import 'session_store.dart';

/// Owns the session. Everything that needs a token gets it here.
class AuthRepository {
  AuthRepository(this._api, this._store);

  final AuthApi _api;
  final SessionStore _store;
  final _expired = StreamController<void>.broadcast();

  Session? _session;
  Future<Session>? _refreshing;

  Session? get session => _session;

  /// Fires when the server ends the session, not when the user logs out.
  Stream<void> get onExpired => _expired.stream;

  Future<Session?> restore() async => _session = await _store.read();

  Future<Session> login(String email, String password) async =>
      _save(await _api.login(email, password));

  Future<Session> register(Registration registration) async =>
      _save(await _api.register(registration));

  /// Keeps the newest profile. Ignored when that user has signed out in the meantime.
  Future<void> updateUser(User user) async {
    final current = _session;
    if (current == null || current.user.id != user.id) return;
    await _save(current.copyWith(user: user));
  }

  /// Signs out on the phone first, so it also works offline.
  Future<void> logout() async {
    final old = _session;
    _session = null;
    await _store.clear();
    if (old != null) {
      unawaited(_api.logout(old.tokens.refreshToken).catchError((_) {}));
    }
  }

  /// Returns a session newer than the one that used [rejectedAccessToken].
  ///
  /// Refresh tokens work only once, and using one twice ends the session. Requests that fail
  /// at the same time must therefore share one refresh.
  Future<Session> refresh(String rejectedAccessToken) {
    final current = _session;
    if (current == null) {
      throw const ApiException('UNAUTHENTICATED', status: 401);
    }
    if (current.tokens.accessToken != rejectedAccessToken) {
      return Future.value(current);
    }
    return _refreshing ??= _refresh(current)
        .whenComplete(() => _refreshing = null);
  }

  Future<Session> _refresh(Session old) async {
    try {
      final tokens = await _api.refresh(old.tokens.refreshToken);
      final current = _session;
      // Compares only the tokens, because the profile may change during the refresh.
      if (current == null || !identical(current.tokens, old.tokens)) {
        // The user logged out while waiting: end the new tokens too.
        unawaited(_api.logout(tokens.refreshToken).catchError((_) {}));
        throw const ApiException('UNAUTHENTICATED', status: 401);
      }
      return await _save(current.copyWith(tokens: tokens));
    } on ApiException catch (error) {
      // Only a clear "no" from the server ends the session. Being offline does not.
      if (error.status == 401 && identical(_session?.tokens, old.tokens)) {
        _session = null;
        await _store.clear();
        _expired.add(null);
      }
      rethrow;
    }
  }

  Future<Session> _save(Session session) async {
    _session = session;
    await _store.write(session);
    return session;
  }

  void dispose() => unawaited(_expired.close());
}
