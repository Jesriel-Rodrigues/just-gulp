import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';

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
      ReminderSettings(defaultAmountMl: 0),
      ReminderSettings(defaultAmountMl: 5001),
      ReminderSettings(summaryMinutes: 1440),
      ReminderSettings(summaryMinutes: 0),
      ReminderSettings(startMinutes: 480, summaryMinutes: 480),
    ];
    for (final settings in invalid) {
      expect(settings.isValid, isFalse, reason: '$settings');
    }
  });
}
