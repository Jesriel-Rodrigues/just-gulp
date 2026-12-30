import 'package:flutter_test/flutter_test.dart';

import '../../testing/localized_app.dart';

void main() {
  test('dates in Portuguese', () {
    final day = DateTime(2026, 12, 29);

    expect(ptTexts.day(day), 'ter., 29/12');
    expect(ptTexts.day(DateTime(2027, 1, 2)), 'sáb., 2/1');
    expect(ptTexts.month(day), 'Dezembro de 2026');
    expect(
      ptTexts.dayRange(DateTime(2026, 12, 27), DateTime(2027, 1, 2)),
      '27/12 a 2/1',
    );
    expect(
      [
        for (var i = 27; i < 34; i++)
          ptTexts.weekdayLetter(DateTime(2026, 12, i)),
      ],
      ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'],
    );
  });

  test('goal label shows what is missing or that the goal was met', () {
    expect(ptTexts.goalLabel(0, 2000), 'faltam 2 L');
    expect(ptTexts.goalLabel(900, 2000), 'faltam 1,1 L');
    expect(ptTexts.goalLabel(1999, 2000), 'faltam 1 ml');
    expect(ptTexts.goalLabel(2000, 2000), 'Meta batida!');
    expect(ptTexts.goalLabel(2500, 2000), 'Meta batida!');
  });
}
