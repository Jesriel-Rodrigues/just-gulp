import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  test('defaults match the design', () {
    const settings = ReminderSettings();
    expect(settings.enabled, isTrue);
    expect(settings.startMinutes, 480);
    expect(settings.endMinutes, 1320);
    expect(settings.intervalMinutes, 60);
    expect(settings.defaultAmountMl, 200);
    expect(settings.summaryMinutes, 1260);
    expect(settings.isValid, isTrue);
  });

  test('isValid rejects values outside the rules', () {
    const invalid = [
      ReminderSettings(startMinutes: 1320, endMinutes: 480),
      ReminderSettings(startMinutes: 480, endMinutes: 480),
      ReminderSettings(startMinutes: -1),
      ReminderSettings(endMinutes: 1440),
      ReminderSettings(intervalMinutes: 45),
      ReminderSettings(chosenAmountMl: 0),
      ReminderSettings(chosenAmountMl: 5001),
      ReminderSettings(summaryMinutes: 1440),
      ReminderSettings(summaryMinutes: 0),
      ReminderSettings(startMinutes: 480, summaryMinutes: 480),
    ];
    for (final settings in invalid) {
      expect(settings.isValid, isFalse, reason: '$settings');
    }
  });

  group('amounts', () {
    const inOunces = ReminderSettings(measure: Measure.fluidOunces);

    test('follow the measure until chosen', () {
      final chosen = inOunces.withDailyGoal(2400).withDefaultAmount(300);

      expect((inOunces.dailyGoalMl, inOunces.defaultAmountMl), (1920, 240));
      expect((chosen.dailyGoalMl, chosen.defaultAmountMl), (2400, 300));
      final inMl = chosen.copyWith(measure: Measure.metric);
      expect((inMl.dailyGoalMl, inMl.defaultAmountMl), (2400, 300));
    });

    test('confirming one leaves it as chosen, or not, as it was', () {
      expect(inOunces.withDailyGoal(1920), inOunces);
      const chosen = ReminderSettings(
        measure: Measure.fluidOunces,
        chosenGoalMl: 1920,
      );
      expect(chosen.withDailyGoal(1920), chosen);
    });

    test('going back to the starting one undoes the choice', () {
      expect(inOunces.withDailyGoal(2400).withDailyGoal(1920), inOunces);
    });
  });
}
