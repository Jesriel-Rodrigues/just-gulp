import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/date_format.dart';

void main() {
  test('dates in Portuguese', () {
    final day = DateTime(2026, 12, 29);

    expect(formatDay(day), 'ter., 29/12');
    expect(formatDay(DateTime(2027, 1, 2)), 'sáb., 2/1');
    expect(formatMonth(day), 'Dezembro de 2026');
    expect(
      formatRange(DateTime(2026, 12, 27), DateTime(2027, 1, 2)),
      '27/12 a 2/1',
    );
  });
}
