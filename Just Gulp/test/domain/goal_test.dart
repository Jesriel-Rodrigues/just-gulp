import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/goal.dart';

void main() {
  test('progress goes from 0 to 1 and stops there', () {
    expect(goalProgress(0, 2000), 0);
    expect(goalProgress(900, 2000), 0.45);
    expect(goalProgress(2000, 2000), 1);
    expect(goalProgress(3500, 2000), 1);
  });

  test('label shows what is missing or that the goal was met', () {
    expect(goalLabel(0, 2000), 'faltam 2 L');
    expect(goalLabel(900, 2000), 'faltam 1,1 L');
    expect(goalLabel(1999, 2000), 'faltam 1 ml');
    expect(goalLabel(2000, 2000), 'Meta batida!');
    expect(goalLabel(2500, 2000), 'Meta batida!');
  });
}
