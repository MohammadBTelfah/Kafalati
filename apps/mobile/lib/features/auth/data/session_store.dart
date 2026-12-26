import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/session.dart';

/// Keeps the whole session under one key, so a crash can never leave half of it behind.
class SessionStore {
  const SessionStore(this._storage);

  static const _key = 'session';
  final FlutterSecureStorage _storage;

  /// Unreadable data counts as signed out: the only way forward is to sign in again.
  Future<Session?> read() async {
    try {
      final json = await _storage.read(key: _key);
      if (json == null) return null;
      return Session.fromJson(jsonDecode(json) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> write(Session session) =>
      _storage.write(key: _key, value: jsonEncode(session.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
