enum AuthResult {
  success,

  /// A pessoa desistiu ou não foi reconhecida.
  denied,

  /// O aparelho não tem biometria nem bloqueio de tela.
  unavailable,

  /// Muitas tentativas: bloqueado temporariamente pelo sistema.
  lockedOut,

  /// O diálogo não pôde abrir (sensor ocupado, erro do sistema).
  failed,
}

/// Por que a identidade está sendo pedida; vira o texto do diálogo.
enum AuthPurpose { showValues, enableLock, disableLock }

/// Confirma a identidade com a biometria ou o bloqueio de tela do aparelho.
abstract interface class Authenticator {
  Future<AuthResult> authenticate(AuthPurpose purpose);
}
