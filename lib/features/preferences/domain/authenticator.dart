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

/// Confirma a identidade com a biometria ou o bloqueio de tela do aparelho.
abstract interface class Authenticator {
  Future<AuthResult> authenticate(String reason);
}
