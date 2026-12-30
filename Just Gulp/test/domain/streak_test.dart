import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/goal.dart';

void main() {
  final today = DateTime(2027, 1, 2);
  DateTime ago(int days) => DateTime(2027, 1, 2 - days);

  test('counts back from today, across years', () {
    final totals = {for (var i = 0; i < 5; i++) ago(i): 2000};
    expect(goalStreak(totals, 2000, today), 5);
  });

  test('today still open does not break the streak', () {
    expect(
      goalStreak({ago(0): 300, ago(1): 2000, ago(2): 2500}, 2000, today),
      2,
    );
    expect(goalStreak({ago(1): 2000}, 2000, today), 1);
  });

  test('a day below the goal or without records ends it', () {
    expect(
      goalStreak({ago(0): 2000, ago(1): 1999, ago(2): 2000}, 2000, today),
      1,
    );
    expect(goalStreak({ago(0): 2000, ago(2): 2000}, 2000, today), 1);
    expect(goalStreak(const {}, 2000, today), 0);
  });
}
