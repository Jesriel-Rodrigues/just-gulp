import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/achievements.dart';
import 'package:just_gulp/domain/goal.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  final now = DateTime(2026, 12, 29, 15, 30);
  DateTime ago(int days, [int hour = 12]) =>
      DateTime(now.year, now.month, now.day - days, hour);
  DrinkEntry drink(
    DateTime at, {
    int ml = 2000,
    DrinkKind kind = DrinkKind.water,
  }) => DrinkEntry(id: 0, amountMl: ml, createdAt: at, kind: kind);
  DrinkRecord record(List<DrinkEntry> entries, [GoalHistory? goals]) =>
      DrinkRecord(
        entries,
        goals: goals ?? [(from: ago(0, 0), goalMl: 2000)],
        measure: Measure.metric,
        now: now,
      );
  Set<Achievement> earned(List<DrinkEntry> entries) => {
    for (final achievement in Achievement.values)
      if (record(entries).earned(achievement)) achievement,
  };

  group('achievements', () {
    test('nothing without drinks', () => expect(earned([]), isEmpty));

    test('the first drink, and the first goal once reached', () {
      expect(earned([drink(now, ml: 200)]), {Achievement.firstDrink});
      expect(earned([drink(now)]), {
        Achievement.firstDrink,
        Achievement.firstGoal,
      });
    });

    test('a streak of the past counts after it ended', () {
      final entries = [for (var i = 10; i < 17; i++) drink(ago(i))];

      expect(
        earned(entries),
        containsAll([Achievement.streak3, Achievement.streak7]),
      );
      expect(earned(entries), isNot(contains(Achievement.streak30)));
      expect(record(entries).streak, (current: 0, best: 7));
    });

    test('today below the goal does not end the streak', () {
      expect(record([drink(ago(1)), drink(ago(2))]).streak.current, 2);
      expect(
        record([drink(ago(1)), drink(ago(2)), drink(now)]).streak.current,
        3,
      );
    });

    test('liters add up every drink', () {
      final entries = [
        for (var i = 0; i < 5; i++)
          drink(ago(i * 3), kind: DrinkKind.values[i]),
      ];
      expect(earned(entries), contains(Achievement.liters10));
      expect(
        earned([...entries.skip(1), drink(now, ml: 1999)]),
        isNot(contains(Achievement.liters10)),
      );
    });
  });

  test('a new goal leaves the days before it as they were', () {
    final entries = [for (var i = 0; i < 5; i++) drink(ago(i), ml: 1000)];

    expect(
      record(entries, [
        (from: ago(9, 0), goalMl: 2000),
        (from: ago(1, 0), goalMl: 1000),
      ]).streak,
      (current: 2, best: 2),
    );
    expect(
      record(entries, [
        (from: ago(9, 0), goalMl: 1000),
        (from: ago(0, 0), goalMl: 2000),
      ]).streak,
      (current: 4, best: 4),
    );
  });

  group('challenges', () {
    ({int current, int best}) days(
      Challenge challenge,
      int startedDaysAgo,
      List<DrinkEntry> entries,
    ) => record(entries).challengeDays(challenge, ago(startedDaysAgo));

    test('days before the start do not count', () {
      final entries = [for (var i = 0; i < 9; i++) drink(ago(i))];

      expect(days(Challenge.weekOnGoal, 2, entries).current, 3);
      expect(days(Challenge.weekOnGoal, 6, entries).best, 7);
    });

    test('a missed day starts the count over', () {
      final entries = [drink(ago(4)), drink(ago(3)), drink(ago(1))];

      expect(days(Challenge.weekOnGoal, 4, entries), (current: 1, best: 2));
    });

    test('a day without soda counts only once it is over', () {
      final entries = [for (var i = 0; i < 3; i++) drink(ago(i), ml: 100)];

      expect(days(Challenge.weekWithoutSoda, 2, entries).current, 2);
    });

    test('a soda starts the count over, today too', () {
      final entries = [
        for (var i = 1; i < 4; i++) drink(ago(i), ml: 100),
        drink(now, ml: 100, kind: DrinkKind.soda),
      ];

      expect(days(Challenge.weekWithoutSoda, 3, entries), (
        current: 0,
        best: 3,
      ));
    });

    test('a day without records does not count as without soda', () {
      final entries = [drink(ago(3)), drink(ago(1))];

      expect(days(Challenge.weekWithoutSoda, 3, entries).current, 1);
    });

    test('mornings end at ten', () {
      final entries = [
        drink(ago(2, 9), ml: 50),
        drink(ago(1, 10), ml: 50),
        drink(ago(0, 7), ml: 50, kind: DrinkKind.coffee),
      ];

      expect(days(Challenge.earlyMornings, 2, entries), (current: 1, best: 1));
    });

    test('a clock moved back leaves nothing done', () {
      expect(days(Challenge.weekOnGoal, -3, [drink(now)]).current, 0);
    });
  });
}
