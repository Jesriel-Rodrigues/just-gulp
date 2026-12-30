import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/goal.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  test('progress goes from 0 to 1 and stops there', () {
    expect(goalProgress(0, 2000), 0);
    expect(goalProgress(900, 2000), 0.45);
    expect(goalProgress(2000, 2000), 1);
    expect(goalProgress(3500, 2000), 1);
  });

  test('in ml the goal is exact', () {
    expect(goalReached(1999, 2000, Measure.metric), isFalse);
    expect(goalReached(2000, 2000, Measure.metric), isTrue);
  });

  test('in fluid ounces the goal is the one shown', () {
    // 83.2 and 83.3 of 83.3 fl oz.
    expect(goalReached(2497, 2500, Measure.fluidOunces), isFalse);
    expect(goalReached(2498, 2500, Measure.fluidOunces), isTrue);
  });

  test('it is reached exactly when both read the same', () {
    for (var goal = 1900; goal < 1930; goal++) {
      for (var total = goal - 6; total <= goal; total++) {
        expect(
          goalReached(total, goal, Measure.fluidOunces),
          formatFluidOunces(total, '.') == formatFluidOunces(goal, '.'),
          reason: '$total of $goal',
        );
      }
    }
  });
}
