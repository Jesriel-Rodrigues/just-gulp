/// How amounts are shown and typed. They are always stored in ml.
enum Measure { metric, fluidOunces }

/// What a typed amount is in.
enum VolumeUnit { ml, liters, fluidOunces }

const minAmountMl = 1;
const maxAmountMl = 5000;

/// The value of nutrition labels in the United States. With the exact 29.57,
/// rounding would leave eight drinks of 8 fl oz short of, or past, 64 fl oz.
const mlPerFluidOunce = 30;
const _mlPerTenth = mlPerFluidOunce ~/ 10;

bool isValidAmount(int ml) => ml >= minAmountMl && ml <= maxAmountMl;

/// Formats [ml] as `300 ml`, `1,4 L` from one liter up, or `8 fl oz`.
String formatVolume(
  int ml, {
  Measure measure = Measure.metric,
  String decimalSeparator = ',',
}) {
  if (measure == Measure.fluidOunces) {
    return '${formatFluidOunces(ml, decimalSeparator)} fl oz';
  }
  if (ml < 1000) return '$ml ml';
  final decimals = (ml % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  final liters = ml ~/ 1000;
  return decimals.isEmpty ? '$liters L' : '$liters$decimalSeparator$decimals L';
}

/// [ml] as precisely as it is shown: exact, or in tenths of a fluid ounce.
int shownMl(int ml, Measure measure) => switch (measure) {
  Measure.metric => ml,
  Measure.fluidOunces => _shownTenths(ml) * _mlPerTenth,
};

/// Rounds to one decimal, but never down to nothing.
int _shownTenths(int ml) {
  final tenths = (ml / _mlPerTenth).round();
  return tenths == 0 && ml > 0 ? 1 : tenths;
}

String formatFluidOunces(int ml, String decimalSeparator) {
  final tenths = _shownTenths(ml);
  final whole = '${tenths ~/ 10}';
  return tenths % 10 == 0 ? whole : '$whole$decimalSeparator${tenths % 10}';
}

final _mlPattern = RegExp(r'^\d{1,4}$');
final _litersPattern = RegExp(r'^(\d{1,4})(?:[.,](\d{1,3}))?$');
final _fluidOuncesPattern = RegExp(r'^(\d{1,3})(?:[.,](\d{1,3}))?$');

/// Reads a typed amount, or returns null when it is not between 1 ml and 5 L.
int? parseAmountMl(String text, VolumeUnit unit) {
  final value = text.trim();
  final int ml;
  switch (unit) {
    case VolumeUnit.ml:
      if (!_mlPattern.hasMatch(value)) return null;
      ml = int.parse(value);
    case VolumeUnit.liters:
      final match = _litersPattern.firstMatch(value);
      if (match == null) return null;
      ml =
          int.parse(match[1]!) * 1000 +
          int.parse((match[2] ?? '').padRight(3, '0'));
    case VolumeUnit.fluidOunces:
      final match = _fluidOuncesPattern.firstMatch(value);
      if (match == null) return null;
      // Rounded to one decimal, which is how it will be shown.
      final tenths = double.parse('${match[1]}.${match[2] ?? 0}') * 10;
      ml = tenths.round() * _mlPerTenth;
  }
  return isValidAmount(ml) ? ml : null;
}
