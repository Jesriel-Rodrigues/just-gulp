import 'volume.dart';

/// The amounts the app starts with, round in each measure.
///
/// They are never stored, so that changing the measure changes them too.
class StarterAmounts {
  const StarterAmounts._({
    required this.goalMl,
    required this.drinkMl,
    required this.quickMl,
  });

  factory StarterAmounts.of(Measure measure) => switch (measure) {
    Measure.metric => const StarterAmounts._(
      goalMl: 2000,
      drinkMl: 200,
      quickMl: [200, 300, 500],
    ),
    // 64, 8, and 8, 12 and 16 fl oz.
    Measure.fluidOunces => const StarterAmounts._(
      goalMl: 64 * mlPerFluidOunce,
      drinkMl: 8 * mlPerFluidOunce,
      quickMl: [
        8 * mlPerFluidOunce,
        12 * mlPerFluidOunce,
        16 * mlPerFluidOunce,
      ],
    ),
  };

  final int goalMl;
  final int drinkMl;
  final List<int> quickMl;
}
