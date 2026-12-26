import 'package:freezed_annotation/freezed_annotation.dart';

part 'session.freezed.dart';
part 'session.g.dart';

/// Matches `User` in docs/openapi.json.
@freezed
abstract class User with _$User {
  const factory User({
    required String id,
    required String email,
    required String fullName,
    required String phone,
    String? photoVersion,
    required DateTime createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

/// Matches `RegisterRequest`.
class Registration {
  const Registration({
    required this.fullName,
    required this.phone,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String phone;
  final String email;
  final String password;
}

/// Matches `Tokens`. The API also sends the access token's lifetime, which the app does not
/// need: it refreshes when the API answers 401, so a wrong phone clock does no harm.
@Freezed(toStringOverride: false)
abstract class Tokens with _$Tokens {
  const factory Tokens({
    required String accessToken,
    required String refreshToken,
  }) = _Tokens;

  factory Tokens.fromJson(Map<String, dynamic> json) => _$TokensFromJson(json);
}

/// Matches `AuthResponse`. This is also what secure storage keeps.
@Freezed(toStringOverride: false)
abstract class Session with _$Session {
  const factory Session({required User user, required Tokens tokens}) =
      _Session;

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);
}
