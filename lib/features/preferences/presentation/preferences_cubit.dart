import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/authenticator.dart';
import '../domain/preferences.dart';

/// Preferências e privacidade. Com o bloqueio ligado, valores só aparecem
/// depois de autenticar e voltam a se ocultar ao sair do app.
class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._repository, this._authenticator)
    : super(_locked(_repository.load()));

  static Preferences _locked(Preferences saved) =>
      saved.biometricLock ? saved.copyWith(hideBalance: true) : saved;

  final PreferencesRepository _repository;
  final Authenticator _authenticator;

  Future<AuthResult>? _authenticating;

  Future<AuthResult> toggleBalance() =>
      setHideBalance(hide: !state.hideBalance);

  /// Ocultar é sempre livre; exibir passa pelo bloqueio.
  Future<AuthResult> setHideBalance({required bool hide}) async {
    if (!hide && state.hideBalance && state.biometricLock) {
      final result = await _authenticate('Confirme para exibir seus valores');
      if (result != AuthResult.success || isClosed) return result;
    }
    _update(state.copyWith(hideBalance: hide));
    return AuthResult.success;
  }

  /// Ligar e desligar exigem autenticação: senão bastaria desligar para ver.
  Future<AuthResult> setBiometricLock({required bool enabled}) async {
    final result = await _authenticate(
      enabled
          ? 'Confirme para ligar o bloqueio'
          : 'Confirme para desligar o bloqueio',
    );
    if (result == AuthResult.success && !isClosed) {
      _update(state.copyWith(biometricLock: enabled));
    }
    return result;
  }

  /// O app saiu da tela. A própria autenticação também tira o app de foco.
  void onBackground() {
    if (state.biometricLock && _authenticating == null && !state.hideBalance) {
      _update(state.copyWith(hideBalance: true));
    }
  }

  void completeOnboarding() => _update(state.copyWith(onboardingDone: true));

  void setTheme(AppThemeMode theme) => _update(state.copyWith(theme: theme));

  Future<AuthResult> _authenticate(String reason) =>
      _authenticating ??= _authenticator
          .authenticate(reason)
          .whenComplete(() => _authenticating = null);

  void _update(Preferences next) {
    emit(next);
    // Falha ao gravar não desfaz a escolha na sessão atual.
    unawaited(_repository.save(next).catchError((Object _) {}));
  }
}
