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

  group('fluid ounces', () {
    String format(int ml) =>
        formatVolume(ml, measure: Measure.fluidOunces, decimalSeparator: '.');
    int? parse(String text) => parseAmountMl(text, VolumeUnit.fluidOunces);

    test('are shown with at most one decimal', () {
      expect(format(0), '0 fl oz');
      expect(format(240), '8 fl oz');
      expect(format(250), '8.3 fl oz');
      expect(format(2000), '66.7 fl oz');
      expect(formatVolume(250, measure: Measure.fluidOunces), '8,3 fl oz');
    });

    test('never hide a small amount', () {
      expect(format(1), '0.1 fl oz');
    });

    test('can be typed with more decimals, which are rounded', () {
      expect(parse('8.33'), parse('8.3'));
      expect(parse('16,91'), parse('16.9'));
      expect(parse('7.96'), parse('8'));
      expect(parse('166.67'), isNull);
      expect(parse('0.04'), isNull);
      expect(parse('8.'), isNull);
    });

    test('add up to the goal without leftovers', () {
      expect(8 * parse('8')!, parse('64'));
      expect(4 * parse('16')!, parse('64'));
      expect(10 * parse('6.4')!, parse('64'));
    });

    test('are read with comma or dot', () {
      expect(parse('8'), 240);
      expect(parse(' 16.9 '), 507);
      expect(parse('16,9'), 507);
      expect(parse('166'), 4980);
    });

    test('are rejected when invalid', () {
      for (final text in ['', 'abc', '0', '0.0', '-1', '167', '8.']) {
        expect(parse(text), isNull, reason: text);
      }
    });

    test('read back as they were shown', () {
      for (var tenths = 1; tenths <= 1660; tenths++) {
        final ml = tenths * 3;
        expect(parse(formatFluidOunces(ml, '.')), ml);
      }
    });
  });
}
