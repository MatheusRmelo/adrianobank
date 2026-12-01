import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/preferences.dart';

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._repository) : super(_repository.load());

  final PreferencesRepository _repository;

  void toggleBalance() =>
      _update(state.copyWith(hideBalance: !state.hideBalance));

  void setTheme(AppThemeMode theme) => _update(state.copyWith(theme: theme));

  void _update(Preferences next) {
    emit(next);
    // Falha ao gravar não desfaz a escolha na sessão atual.
    unawaited(_repository.save(next).catchError((Object _) {}));
  }
}
