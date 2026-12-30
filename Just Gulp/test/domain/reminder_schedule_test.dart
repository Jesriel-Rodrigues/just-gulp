import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';

void main() {
  group('quietUntil', () {
    const settings = ReminderSettings();
    final now = DateTime(2026, 12, 31, 15, 30);
    final tomorrow = DateTime(2027);

    test('is midnight once the goal is met', () {
      expect(quietUntil(settings, now, totalMl: 1999), isNull);
      expect(quietUntil(settings, now, totalMl: 2000), tomorrow);
    });

    test('is the end of a pause, unless it is over', () {
      expect(
        quietUntil(settings.copyWith(pausedUntil: tomorrow), now, totalMl: 0),
        tomorrow,
      );
      expect(
        quietUntil(
          settings.copyWith(pausedUntil: DateTime(2026, 12, 31)),
          now,
          totalMl: 0,
        ),
        isNull,
      );
    });

    test('is half an interval after the last drink', () {
      final drank = DateTime(2026, 12, 31, 15, 20);
      DateTime? until(ReminderSettings settings) =>
          quietUntil(settings, now, totalMl: 200, lastDrinkAt: drank);

      expect(until(settings), DateTime(2026, 12, 31, 15, 50));
      expect(
        until(settings.copyWith(intervalMinutes: 180)),
        DateTime(2026, 12, 31, 16, 50),
      );
      expect(until(settings.copyWith(skipAfterDrink: false)), isNull);
    });

    test('is the latest of its reasons', () {
      expect(
        quietUntil(settings, now, totalMl: 2000, lastDrinkAt: now),
        tomorrow,
      );
    });

    test('ignores the goal when the option is off', () {
      expect(
        quietUntil(settings.copyWith(stopAtGoal: false), now, totalMl: 2000),
        isNull,
      );
    });
  });

  test('default times run hourly from start to end, both included', () {
    final times = reminderTimes(const ReminderSettings());
    expect(times.length, 15);
    expect(times.first, 480);
    expect(times.last, 1320);
  });

  test('never exceeds 48 times', () {
    const settings = ReminderSettings(
      startMinutes: 0,
      endMinutes: 1439,
      intervalMinutes: 30,
    );
    expect(reminderTimes(settings).length, maxReminders);
  });

  test('stops at the last interval that fits before the end', () {
    const settings = ReminderSettings(
      startMinutes: 480,
      endMinutes: 600,
      intervalMinutes: 90,
    );
    expect(reminderTimes(settings), [480, 570]);
  });

  test('nextOccurrence is always after now', () {
    expect(
      nextOccurrence(480, DateTime(2026, 12, 29, 7, 59)),
      DateTime(2026, 12, 29, 8),
    );
    expect(
      nextOccurrence(480, DateTime(2026, 12, 29, 8)),
      DateTime(2026, 12, 30, 8),
    );
    expect(
      nextOccurrence(480, DateTime(2026, 12, 31, 9)),
      DateTime(2027, 1, 1, 8),
    );
  });

  test('summaryId is distinct within any week and stable during a day', () {
    final ids = {
      for (var i = 0; i < 7; i++) summaryId(DateTime(2026, 12, 29 + i)),
    };
    expect(ids.length, 7);
    expect(
      summaryId(DateTime(2026, 12, 29, 23, 59)),
      summaryId(DateTime(2026, 12, 29)),
    );
  });
}
