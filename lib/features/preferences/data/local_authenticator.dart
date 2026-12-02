import 'package:local_auth/local_auth.dart';

import '../domain/authenticator.dart';

class LocalAuthenticator implements Authenticator {
  LocalAuthenticator([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<AuthResult> authenticate(String reason) async {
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
