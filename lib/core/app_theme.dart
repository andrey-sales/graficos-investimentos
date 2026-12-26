import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final light = _build(
    brightness: Brightness.light,
    page: const Color(0xFFF9F9F9),
    surface: const Color(0xFFFFFFFF),
    ink: const Color(0xFF191919),
    colors: const ChartColors(
      positive: Color(0xFF257DE0),
      negative: Color(0xFFEC4647),
      grid: Color(0xFFE7E7E7),
      baseline: Color(0xFFC2C2C2),
      label: Color(0xFF666666),
    ),
  );

  static final dark = _build(
    brightness: Brightness.dark,
    page: const Color(0xFF0B0B0B),
    surface: const Color(0xFF191919),
    ink: const Color(0xFFEFEFEF),
    colors: const ChartColors(
      positive: Color(0xFF338CED),
      negative: Color(0xFFEB6263),
      grid: Color(0xFF303030),
      baseline: Color(0xFF474747),
      label: Color(0xFF9C9C9C),
    ),
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color page,
    required Color surface,
    required Color ink,
    required ChartColors colors,
  }) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.positive,
        brightness: brightness,
        surface: page,
        onSurface: ink,
        onSurfaceVariant: colors.label,
      ),
      scaffoldBackgroundColor: page,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.grid),
        ),
      ),
      extensions: [colors],
    );
  }
}

class ChartColors extends ThemeExtension<ChartColors> {
  const ChartColors({
    required this.positive,
    required this.negative,
    required this.grid,
    required this.baseline,
    required this.label,
  });

  final Color positive;
  final Color negative;
  final Color grid;
  final Color baseline;
  final Color label;

  static ChartColors of(BuildContext context) =>
      Theme.of(context).extension<ChartColors>()!;

  @override
  ChartColors copyWith({
    Color? positive,
    Color? negative,
    Color? grid,
    Color? baseline,
    Color? label,
  }) {
    return ChartColors(
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      grid: grid ?? this.grid,
      baseline: baseline ?? this.baseline,
      label: label ?? this.label,
    );
  }

  @override
  ChartColors lerp(ChartColors? other, double t) {
    if (other == null) return this;
    return ChartColors(
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      grid: Color.lerp(grid, other.grid, t)!,
      baseline: Color.lerp(baseline, other.baseline, t)!,
      label: Color.lerp(label, other.label, t)!,
    );
  }
}
