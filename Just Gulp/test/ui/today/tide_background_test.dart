import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:just_gulp/ui/today/widgets/tide_background.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/calm_water.dart';

void main() {
  test('water starts low and stops below the top', () {
    expect(waterHeight(0), 0.06);
    expect(waterHeight(0.5), closeTo(0.5, 0.05));
    expect(waterHeight(1), 0.92);
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: buildTheme(Brightness.light),
      home: const TideBackground(progress: 0.4),
    ),
  );

  testWidgets('waves keep moving', (tester) async {
    await pump(tester);
    await tester.pump(const Duration(seconds: 5));

    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('waves stand still when animations are off', (tester) async {
    calmWater(tester);
    await pump(tester);
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });
}
