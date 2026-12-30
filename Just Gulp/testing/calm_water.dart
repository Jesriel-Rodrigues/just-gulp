import 'package:flutter_test/flutter_test.dart';

/// Turns animations off, as the waves would keep pumpAndSettle from ending.
void calmWater(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}
