import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    test('$brightness text is readable on every surface it sits on', () {
      final theme = buildTheme(brightness);
      final colors = theme.colorScheme;
      final tide = theme.extension<TideColors>()!;

      for (final (name, text, ground) in [
        ('surface', colors.onSurface, colors.surface),
        ('muted', colors.onSurfaceVariant, colors.surface),
        ('primary button', colors.onPrimary, colors.primary),
        (
          'tonal button',
          colors.onSecondaryContainer,
          colors.secondaryContainer,
        ),
        ('text button', colors.primary, colors.surface),
        ('on water', colors.onSurface, tide.front),
        ('on back wave', colors.onSurface, tide.back),
      ]) {
        expect(contrast(text, ground), greaterThanOrEqualTo(4.5), reason: name);
      }
    });
  }

  test('titles and numbers use the round font', () {
    final text = buildTheme(Brightness.light).textTheme;
    expect(text.displayLarge!.fontFamily, 'Fredoka');
    expect(text.titleLarge!.fontFamily, 'Fredoka');
    expect(text.bodyLarge!.fontFamily, 'Nunito');
  });
}
