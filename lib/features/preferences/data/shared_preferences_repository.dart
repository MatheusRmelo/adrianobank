import 'package:shared_preferences/shared_preferences.dart';

import '../domain/preferences.dart';

/// Preferências não sensíveis.
class SharedPreferencesRepository implements PreferencesRepository {
  const SharedPreferencesRepository(this._store);

  static const _hideBalance = 'hide_balance';
  static const _theme = 'theme';

  final SharedPreferences _store;

  @override
  Preferences load() {
    final hide = _store.get(_hideBalance);
    final theme = _store.get(_theme);
    return Preferences(
      hideBalance: hide is bool && hide,
      theme: AppThemeMode.values.asNameMap()[theme] ?? AppThemeMode.system,
    );
  }

  @override
  Future<void> save(Preferences preferences) async {
    await _store.setBool(_hideBalance, preferences.hideBalance);
    await _store.setString(_theme, preferences.theme.name);
  }
}
