import 'package:material_ui/material_ui.dart';

/// Cores semânticas que não existem no [ColorScheme].
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.income,
    required this.expense,
    required this.chartIncome,
    required this.chartExpense,
    required this.muted,
    required this.warning,
  });

  final Color income;
  final Color expense;

  /// Par validado para daltonismo; não usar em texto.
  final Color chartIncome;
  final Color chartExpense;
  final Color muted;
  final Color warning;

  static const light = AppColors(
    income: Color(0xFF1B7A43),
    expense: Color(0xFFB3382C),
    chartIncome: Color(0xFF00897B),
    chartExpense: Color(0xFFD0603A),
    muted: Color(0xFF556168),
    warning: Color(0xFFFFF1D6),
  );

  static const dark = AppColors(
    income: Color(0xFF5FD08F),
    expense: Color(0xFFFF8A7D),
    chartIncome: Color(0xFF26A08A),
    chartExpense: Color(0xFFD9703F),
    muted: Color(0xFFA3AEB4),
    warning: Color(0xFF3A2F16),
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
  static const radius = 16.0;

  static final ThemeData light = _build(
    brightness: Brightness.light,
    background: const Color(0xFFFFFFFF),
    surface: const Color(0xFFF4F6F7),
    text: const Color(0xFF14191C),
    accent: const Color(0xFF0B6B5D),
    onAccent: const Color(0xFFFFFFFF),
    colors: AppColors.light,
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    background: const Color(0xFF0F1214),
    surface: const Color(0xFF1A1F22),
    text: const Color(0xFFF1F4F5),
    accent: const Color(0xFF4FD1B8),
    onAccent: const Color(0xFF06251F),
    colors: AppColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color text,
    required Color accent,
    required Color onAccent,
    required AppColors colors,
  }) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: onAccent,
          surface: background,
          onSurface: text,
          onSurfaceVariant: colors.muted,
          surfaceContainerHighest: surface,
          surfaceContainer: background,
          surfaceContainerLow: background,
          secondaryContainer: surface,
          onSecondaryContainer: text,
          error: colors.expense,
          outlineVariant: surface,
        );
    final base = ThemeData(colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: background,
      extensions: [colors],
      textTheme: base.textTheme.apply(bodyColor: text, displayColor: text),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: surface,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide.none,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accent,
        checkmarkColor: onAccent,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.selected) ? onAccent : text,
          ),
        ),
      ),
    );
  }
}
