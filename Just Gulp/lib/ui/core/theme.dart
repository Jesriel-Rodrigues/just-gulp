import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const _ink = Color(0xFF06344A);
const _night = Color(0xFF04202D);

/// Colors of the water, on the today screen and in the history.
class TideColors extends ThemeExtension<TideColors> {
  const TideColors({
    required this.back,
    required this.front,
    required this.sun,
    required this.glass,
    required this.glassEdge,
    required this.bar,
    required this.barOnGoal,
  });

  final Color back;
  final Color front;

  /// The sun by day and the moon by night.
  final Color sun;

  /// A card that lets the water show through.
  final Color glass;
  final Color glassEdge;

  /// History bars, stronger on the days that reached the goal.
  final Color bar;
  final Color barOnGoal;

  @override
  TideColors copyWith({
    Color? back,
    Color? front,
    Color? sun,
    Color? glass,
    Color? glassEdge,
    Color? bar,
    Color? barOnGoal,
  }) => TideColors(
    back: back ?? this.back,
    front: front ?? this.front,
    sun: sun ?? this.sun,
    glass: glass ?? this.glass,
    glassEdge: glassEdge ?? this.glassEdge,
    bar: bar ?? this.bar,
    barOnGoal: barOnGoal ?? this.barOnGoal,
  );

  @override
  TideColors lerp(TideColors? other, double t) => other == null
      ? this
      : TideColors(
          back: Color.lerp(back, other.back, t)!,
          front: Color.lerp(front, other.front, t)!,
          sun: Color.lerp(sun, other.sun, t)!,
          glass: Color.lerp(glass, other.glass, t)!,
          glassEdge: Color.lerp(glassEdge, other.glassEdge, t)!,
          bar: Color.lerp(bar, other.bar, t)!,
          barOnGoal: Color.lerp(barOnGoal, other.barOnGoal, t)!,
        );
}

/// Colors of the droplet, which is drawn the same on the light and dark themes
/// except for what is outside its body.
class DropletColors extends ThemeExtension<DropletColors> {
  const DropletColors({required this.sleep});

  /// The letters it sleeps with, straight over the background.
  final Color sleep;

  Color get ink => _ink;
  Color get empty => const Color(0xFFF7FDFF);
  Color get water => const Color(0xFF2FB4DA);
  Color get shine => const Color(0xCCFFFFFF);
  Color get cheek => const Color(0xA6FF9E9E);
  Color get tongue => const Color(0xFFFF8A80);
  Color get star => const Color(0xFFFFD24A);

  @override
  DropletColors copyWith({Color? sleep}) =>
      DropletColors(sleep: sleep ?? this.sleep);

  @override
  DropletColors lerp(DropletColors? other, double t) => other == null
      ? this
      : DropletColors(sleep: Color.lerp(sleep, other.sleep, t)!);
}

const _lightColors = ColorScheme.light(
  primary: _ink,
  onPrimary: Colors.white,
  secondary: Color(0xFF0B6F96),
  onSecondary: Colors.white,
  secondaryContainer: Color(0xFFFFD24A),
  onSecondaryContainer: _ink,
  surface: Color(0xFFEDFBFF),
  onSurface: _ink,
  onSurfaceVariant: Color(0xFF3A5F70),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: Colors.white,
  surfaceContainer: Colors.white,
  surfaceContainerHigh: Colors.white,
  surfaceContainerHighest: Color(0xFFD5F1F9),
  outline: Color(0xFF557B8C),
  outlineVariant: Color(0xFFBFE0EA),
  inverseSurface: _ink,
  onInverseSurface: Colors.white,
  inversePrimary: Color(0xFFFFD24A),
);

const _darkColors = ColorScheme.dark(
  primary: Color(0xFF7FE0F2),
  onPrimary: _night,
  secondary: Color(0xFF7FE0F2),
  onSecondary: _night,
  secondaryContainer: Color(0xFFFFD24A),
  onSecondaryContainer: _night,
  surface: _night,
  onSurface: Color(0xFFE4F6FB),
  onSurfaceVariant: Color(0xFFA9CBD8),
  surfaceContainerLowest: Color(0xFF021722),
  surfaceContainerLow: Color(0xFF0A2E3E),
  surfaceContainer: Color(0xFF0A2E3E),
  surfaceContainerHigh: Color(0xFF103A4D),
  surfaceContainerHighest: Color(0xFF17475C),
  outline: Color(0xFF7FA6B5),
  outlineVariant: Color(0xFF1F4B5E),
  inverseSurface: Color(0xFFE4F6FB),
  onInverseSurface: _night,
  inversePrimary: _ink,
);

const _lightTide = TideColors(
  back: Color(0xFFA6E8F5),
  front: Color(0xFF5CCDE8),
  sun: Color(0xFFFFD24A),
  glass: Color(0x6BFFFFFF),
  glassEdge: Color(0xBFFFFFFF),
  bar: Color(0xFF2B98BC),
  barOnGoal: Color(0xFF075576),
);

const _darkTide = TideColors(
  back: Color(0xFF0A4258),
  front: Color(0xFF0B5975),
  sun: Color(0xFF123F53),
  glass: Color(0x6104202D),
  glassEdge: Color(0x477FE0F2),
  bar: Color(0xFF3A93AE),
  barOnGoal: Color(0xFF9BEBFA),
);

const _lightDroplet = DropletColors(sleep: _ink);
const _darkDroplet = DropletColors(sleep: Color(0xFFE4F6FB));

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ThemeData(
    colorScheme: dark ? _darkColors : _lightColors,
    fontFamily: 'Nunito',
    extensions: [
      dark ? _darkTide : _lightTide,
      dark ? _darkDroplet : _lightDroplet,
    ],
  );
  TextStyle? round(TextStyle? style) =>
      style?.copyWith(fontFamily: 'Fredoka', fontWeight: FontWeight.w600);
  final text = base.textTheme;
  final textTheme = text.copyWith(
    displayLarge: round(text.displayLarge),
    displayMedium: round(text.displayMedium),
    headlineMedium: round(text.headlineMedium),
    headlineSmall: round(text.headlineSmall),
    titleLarge: round(text.titleLarge),
    titleMedium: round(text.titleMedium),
    labelLarge: text.labelLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: base.colorScheme.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        color: base.colorScheme.onSurface,
        fontSize: 26,
      ),
      systemOverlayStyle: dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
