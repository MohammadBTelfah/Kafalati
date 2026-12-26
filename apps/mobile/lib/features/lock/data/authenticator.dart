import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../../../l10n/app_localizations.dart';

enum AuthResult {
  success,

  /// The user closed the question.
  canceled,

  /// Too many wrong attempts, or the sensor does not work at the moment.
  failed,

  /// The phone has no fingerprint, face or code to ask for.
  unavailable,
}

/// Asks the phone who is holding it. The app never sees the fingerprint. Tests replace it.
class Authenticator {
  Authenticator(this._auth);

  final LocalAuthentication _auth;

  /// Falls back to the phone's own code, so a wet finger never locks anyone out.
  Future<AuthResult> authenticate(AppLocalizations l10n) async {
    try {
      final passed = await _auth.authenticate(
        localizedReason: l10n.lockReason,
        persistAcrossBackgrounding: true,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: l10n.lockTitle,
            signInHint: '',
            cancelButton: l10n.cancel,
          ),
        ],
      );
      return passed ? AuthResult.success : AuthResult.failed;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.noCredentialsSet => AuthResult.unavailable,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.timeout => AuthResult.canceled,
        _ => AuthResult.failed,
      };
    }
  }
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => Authenticator(LocalAuthentication()),
);
