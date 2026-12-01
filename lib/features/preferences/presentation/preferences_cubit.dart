import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/preferences.dart';

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._repository) : super(_repository.load());

  final PreferencesRepository _repository;

  void toggleBalance() =>
      _update(state.copyWith(hideBalance: !state.hideBalance));

  void setHideBalance({required bool hide}) =>
      _update(state.copyWith(hideBalance: hide));

  void completeOnboarding() => _update(state.copyWith(onboardingDone: true));

  void setTheme(AppThemeMode theme) => _update(state.copyWith(theme: theme));

  void _update(Preferences next) {
    emit(next);
    // Falha ao gravar não desfaz a escolha na sessão atual.
    unawaited(_repository.save(next).catchError((Object _) {}));
  }
}
