import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tokens visuais. As telas não usam cores fora daqui.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.hero,
    required this.heroDetail,
    required this.onHero,
    required this.onHeroMuted,
    required this.accent,
    required this.onAccent,
    required this.brand,
    required this.onBrand,
    required this.income,
    required this.incomeSurface,
    required this.danger,
    required this.warning,
    required this.chartIncome,
    required this.chartExpense,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color text;
  final Color muted;

  /// Bloco de destaque do topo.
  final Color hero;
  final Color heroDetail;
  final Color onHero;
  final Color onHeroMuted;

  /// Amarelo-manga: só para o que deve ser notado primeiro.
  final Color accent;
  final Color onAccent;
  final Color brand;
  final Color onBrand;
  final Color income;
  final Color incomeSurface;
  final Color danger;
  final Color warning;

  /// Par validado para daltonismo; não usar em texto.
  final Color chartIncome;
  final Color chartExpense;

  static const light = AppColors(
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF2F5F4),
    border: Color(0xFFE1E8E6),
    text: Color(0xFF10201F),
    muted: Color(0xFF55655F),
    hero: Color(0xFF0B3B3C),
    heroDetail: Color(0xFF124C4D),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFB9D0CE),
    accent: Color(0xFFFFB224),
    onAccent: Color(0xFF2B1B00),
    brand: Color(0xFF0B3B3C),
    onBrand: Color(0xFFFFFFFF),
    income: Color(0xFF14703C),
    incomeSurface: Color(0xFFE2F3E8),
    danger: Color(0xFFB3382C),
    warning: Color(0xFFFFF1D6),
    chartIncome: Color(0xFF00897B),
    chartExpense: Color(0xFFD0603A),
  );

  static const dark = AppColors(
    background: Color(0xFF0D1415),
    surface: Color(0xFF172022),
    border: Color(0xFF26333A),
    text: Color(0xFFEFF5F4),
    muted: Color(0xFFA3B3B0),
    hero: Color(0xFF0A2C2E),
    heroDetail: Color(0xFF10393B),
    onHero: Color(0xFFFFFFFF),
    onHeroMuted: Color(0xFFB9D0CE),
    accent: Color(0xFFFFB224),
    onAccent: Color(0xFF2B1B00),
    brand: Color(0xFF7FD6C8),
    onBrand: Color(0xFF06251F),
    income: Color(0xFF6AD797),
    incomeSurface: Color(0xFF16352A),
    danger: Color(0xFFFF8A7D),
    warning: Color(0xFF3A2F16),
    chartIncome: Color(0xFF26A08A),
    chartExpense: Color(0xFFD9703F),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get texts => theme.textTheme;

  AppColors get colors => theme.extension<AppColors>()!;
}

abstract final class AppTheme {
  static const radius = 20.0;
  static const gutter = 20.0;

  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  /// Barra de status sobre o bloco escuro do topo.
  static const onHeroOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  static ThemeData _build(Brightness brightness, AppColors colors) {
    TextStyle style(double size, FontWeight weight, {double height = 1.4}) =>
        TextStyle(
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: size >= 20 ? -0.6 : 0,
          color: colors.text,
          // Algarismos de mesma largura: valores alinham entre linhas.
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final texts = TextTheme(
      displaySmall: style(38, FontWeight.w800, height: 1.15),
      headlineMedium: style(28, FontWeight.w800, height: 1.2),
      titleLarge: style(20, FontWeight.w700),
      titleMedium: style(17, FontWeight.w700),
      titleSmall: style(15, FontWeight.w700),
      bodyLarge: style(15, FontWeight.w600),
      bodyMedium: style(15, FontWeight.w500),
      bodySmall: style(13, FontWeight.w500),
      labelLarge: style(15, FontWeight.w700),
      labelMedium: style(13, FontWeight.w700),
      labelSmall: style(12, FontWeight.w600),
    );
    return ThemeData(
      brightness: brightness,
      fontFamily: 'Jakarta',
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.light.hero,
            brightness: brightness,
          ).copyWith(
            primary: colors.brand,
            onPrimary: colors.onBrand,
            surface: colors.background,
            onSurface: colors.text,
            error: colors.danger,
          ),
      scaffoldBackgroundColor: colors.background,
      textTheme: texts.apply(fontFamily: 'Jakarta'),
      extensions: [colors],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      hoverColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SlideFade(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: _SlideFade(),
        },
      ),
    );
  }
}

/// Entra deslizando pouco e aparecendo; a tela anterior fica parada.
class _SlideFade extends PageTransitionsBuilder {
  const _SlideFade();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curve = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.08, 0),
          end: Offset.zero,
        ).animate(curve),
        child: child,
      ),
    );
  }
}
