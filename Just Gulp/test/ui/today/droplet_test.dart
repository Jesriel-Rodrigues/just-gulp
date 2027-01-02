import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:just_gulp/ui/today/widgets/droplet.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/calm_water.dart';
import '../../../testing/localized_app.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    int totalMl, {
    Brightness brightness = Brightness.light,
  }) => tester.pumpWidget(
    LocalizedApp(
      theme: buildTheme(brightness),
      home: Center(child: Droplet(totalMl: totalMl, goalMl: 2000)),
    ),
  );
  bool jumping(WidgetTester tester) =>
      tester.state<DropletState>(find.byType(Droplet)).jumping;

  testWidgets('tells screen readers how it feels', (tester) async {
    for (final (totalMl, label) in const [
      (0, 'Gota com sono'),
      (400, 'Gota acordando'),
      (1000, 'Gota contente'),
      (1600, 'Gota animada'),
      (2000, 'Gota festejando'),
    ]) {
      await show(tester, totalMl);

      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
  });

  testWidgets('jumps at every drink, even past the goal', (tester) async {
    await show(tester, 1900);
    expect(jumping(tester), isFalse);

    for (final totalMl in [2100, 2300]) {
      await show(tester, totalMl);
      await tester.pump(const Duration(milliseconds: 300));
      expect(jumping(tester), isTrue);

      await tester.pump(const Duration(seconds: 1));
      expect(jumping(tester), isFalse);
    }
  });

  testWidgets('does not jump when a drink is deleted', (tester) async {
    await show(tester, 1000);
    await show(tester, 800);
    await tester.pump(const Duration(milliseconds: 100));

    expect(jumping(tester), isFalse);
  });

  testWidgets('stands still when animations are off', (tester) async {
    calmWater(tester);
    await show(tester, 200);
    await show(tester, 2000);
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
    expect(find.bySemanticsLabel('Gota festejando'), findsOneWidget);
  });

  testWidgets('stands still when the iPhone reduces motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(tester, 200);
    await show(tester, 1000);
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  test('water rises from the first drink on', () {
    expect(dropletWaterTop(0.05), lessThan(dropletWaterTop(0)));
    expect(dropletWaterTop(0.1), lessThan(dropletWaterTop(0.05)));
    expect(dropletWaterTop(1), 24);
  });

  testWidgets('draws every mood through its whole loop', (tester) async {
    for (final brightness in Brightness.values) {
      for (final totalMl in [0, 400, 1000, 1600, 2000]) {
        await show(tester, totalMl, brightness: brightness);
        for (var i = 0; i < 26; i++) {
          await tester.pump(const Duration(milliseconds: 490));
        }
        expect(tester.takeException(), isNull);
      }
    }
  });
}
