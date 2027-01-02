import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/ui/core/drink_kind.dart';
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
        for (final under in [colors.surface, tide.back, tide.front])
          ('on glass', colors.onSurface, Color.alphaBlend(tide.glass, under)),
        ('icon on sun or moon', colors.onSurfaceVariant, tide.sun),
      ]) {
        expect(contrast(text, ground), greaterThanOrEqualTo(4.5), reason: name);
      }

      // Shapes need less contrast than text.
      for (final bar in [tide.bar, tide.barOnGoal]) {
        expect(contrast(bar, colors.surfaceContainerLow), greaterThan(3));
      }
      expect(contrast(tide.bar, tide.barOnGoal), greaterThan(2));
    });
  }

  test('every drink has its own color, with a visible icon', () {
    for (final kind in DrinkKind.values) {
      expect(
        contrast(kind.onColor, kind.color),
        greaterThan(3),
        reason: kind.name,
      );
    }
    expect({for (final kind in DrinkKind.values) kind.color}, hasLength(6));
  });

  test('building the same theme again changes nothing', () {
    for (final brightness in Brightness.values) {
      expect(buildTheme(brightness), buildTheme(brightness));
    }
  });

  test('status bar icons contrast with the background', () {
    Brightness? icons(Brightness brightness) =>
        buildTheme(brightness)
            .appBarTheme
            .systemOverlayStyle
            ?.statusBarIconBrightness;

    expect(icons(Brightness.light), Brightness.dark);
    expect(icons(Brightness.dark), Brightness.light);
  });

  test('titles and numbers use the round font', () {
    final text = buildTheme(Brightness.light).textTheme;
    expect(text.displayLarge!.fontFamily, 'Fredoka');
    expect(text.titleLarge!.fontFamily, 'Fredoka');
    expect(text.bodyLarge!.fontFamily, 'Nunito');
  });
}
