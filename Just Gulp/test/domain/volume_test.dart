import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/volume.dart';

void main() {
  test('formatVolume shows ml below one liter and liters from there', () {
    expect(formatVolume(0), '0 ml');
    expect(formatVolume(999), '999 ml');
    expect(formatVolume(1000), '1 L');
    expect(formatVolume(1400), '1,4 L');
    expect(formatVolume(1250), '1,25 L');
    expect(formatVolume(1005), '1,005 L');
    expect(formatVolume(10000), '10 L');
  });

  test('parseAmountMl accepts whole ml', () {
    expect(parseAmountMl('300', VolumeUnit.ml), 300);
    expect(parseAmountMl('1', VolumeUnit.ml), 1);
    expect(parseAmountMl('5000', VolumeUnit.ml), 5000);
  });

  test('parseAmountMl accepts liters with comma or dot', () {
    expect(parseAmountMl(' 1,5 ', VolumeUnit.liters), 1500);
    expect(parseAmountMl('1.5', VolumeUnit.liters), 1500);
    expect(parseAmountMl('0,29', VolumeUnit.liters), 290);
    expect(parseAmountMl('5', VolumeUnit.liters), 5000);
  });

  test('parseAmountMl rejects invalid ml', () {
    for (final text in ['', 'abc', '0', '-1', '5001', '1,5']) {
      expect(parseAmountMl(text, VolumeUnit.ml), isNull, reason: text);
    }
  });

  test('parseAmountMl rejects invalid liters', () {
    for (final text in ['', 'abc', '0', '-1', '5,1', 'NaN', 'Infinity']) {
      expect(parseAmountMl(text, VolumeUnit.liters), isNull, reason: text);
    }
  });
}
