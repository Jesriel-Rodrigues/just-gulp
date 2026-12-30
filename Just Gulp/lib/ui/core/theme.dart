import 'package:material_ui/material_ui.dart';

ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF0277BD),
    brightness: brightness,
  ),
);
