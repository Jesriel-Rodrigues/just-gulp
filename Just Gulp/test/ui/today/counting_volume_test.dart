import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/today/widgets/counting_volume.dart';

import '../../../testing/calm_water.dart';

void main() {
  Future<void> show(WidgetTester tester, int ml) => tester.pumpWidget(
    MediaQuery.fromView(
      view: tester.view,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: CountingVolume(ml),
      ),
    ),
  );
  String text(WidgetTester tester) =>
      tester.widget<Text>(find.byType(Text)).data!;

  testWidgets('opens on the total and counts up to the next one', (
    tester,
  ) async {
    await show(tester, 200);
    expect(text(tester), '200 ml');

    await show(tester, 500);
    await tester.pump(const Duration(milliseconds: 300));
    final midway = int.parse(text(tester).split(' ').first);
    expect(midway, allOf(greaterThan(200), lessThan(500)));

    await tester.pumpAndSettle();
    expect(text(tester), '500 ml');
  });

  testWidgets('changes at once when animations are off', (tester) async {
    calmWater(tester);
    await show(tester, 200);
    await show(tester, 500);
    await tester.pump();

    expect(text(tester), '500 ml');
  });
}
