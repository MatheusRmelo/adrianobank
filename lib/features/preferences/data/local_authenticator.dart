import 'dart:ui' show PlatformDispatcher;

import 'package:local_auth/local_auth.dart';

import '../domain/authenticator.dart';
import '../../../l10n/l10n.dart';

class LocalAuthenticator implements Authenticator {
  LocalAuthenticator([LocalAuthentication? auth, L10n Function()? texts])
    : _auth = auth ?? LocalAuthentication(),
      _texts = texts ?? (() => l10nFor(PlatformDispatcher.instance.locale));

  final LocalAuthentication _auth;

  /// O diálogo é do sistema: o texto segue o idioma do aparelho.
  final L10n Function() _texts;

  @override
  Future<AuthResult> authenticate(AuthPurpose purpose) async {
    final texts = _texts();
    final reason = switch (purpose) {
      AuthPurpose.showValues => texts.authReasonShow,
      AuthPurpose.enableLock => texts.authReasonLockOn,
      AuthPurpose.disableLock => texts.authReasonLockOff,
    };
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
      // biometricOnly fica desligado: quem não tem biometria usa o PIN.
      return await _auth.authenticate(
            localizedReason: reason,
            persistAcrossBackgrounding: true,
          )
          ? AuthResult.success
          : AuthResult.denied;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => AuthResult.lockedOut,
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware ||
        LocalAuthExceptionCode.noBiometricsEnrolled => AuthResult.unavailable,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.userRequestedFallback => AuthResult.denied,
        _ => AuthResult.failed,
      };
    } on Exception {
      // Na dúvida, o valor continua oculto.
      return AuthResult.failed;
    }
  }
}
