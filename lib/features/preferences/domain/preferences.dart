import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

class Preferences extends Equatable {
  const Preferences({
    this.hideBalance = false,
    this.theme = AppThemeMode.system,
    this.onboardingDone = false,
    this.biometricLock = false,
  });

  final bool hideBalance;
  final AppThemeMode theme;

  /// O tutorial inicial já foi concluído ou pulado.
  final bool onboardingDone;

  /// Exige biometria (ou PIN) para exibir valores.
  final bool biometricLock;

  Preferences copyWith({
    bool? hideBalance,
    AppThemeMode? theme,
    bool? onboardingDone,
    bool? biometricLock,
  }) => Preferences(
    hideBalance: hideBalance ?? this.hideBalance,
    theme: theme ?? this.theme,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    biometricLock: biometricLock ?? this.biometricLock,
  );

  @override
  List<Object?> get props => [
    hideBalance,
    theme,
    onboardingDone,
    biometricLock,
  ];
}

abstract interface class PreferencesRepository {
  Preferences load();

  Future<void> save(Preferences preferences);
}
