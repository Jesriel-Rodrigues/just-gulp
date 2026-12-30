import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/goal.dart';

void main() {
  test('progress goes from 0 to 1 and stops there', () {
    expect(goalProgress(0, 2000), 0);
    expect(goalProgress(900, 2000), 0.45);
    expect(goalProgress(2000, 2000), 1);
    expect(goalProgress(3500, 2000), 1);
  });
}
