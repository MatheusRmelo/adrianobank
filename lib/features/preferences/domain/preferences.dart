import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class Preferences extends Equatable {
  const Preferences({
    this.hideBalance = false,
    this.theme = AppThemeMode.system,
  });

  final bool hideBalance;
  final AppThemeMode theme;

  Preferences copyWith({bool? hideBalance, AppThemeMode? theme}) => Preferences(
    hideBalance: hideBalance ?? this.hideBalance,
    theme: theme ?? this.theme,
  );

  @override
  List<Object?> get props => [hideBalance, theme];
}

abstract interface class PreferencesRepository {
  Preferences load();

  Future<void> save(Preferences preferences);
}
