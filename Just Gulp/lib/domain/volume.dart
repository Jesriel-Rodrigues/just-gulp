enum VolumeUnit { ml, liters }

const minAmountMl = 1;
const maxAmountMl = 5000;

bool isValidAmount(int ml) => ml >= minAmountMl && ml <= maxAmountMl;

/// Formats [ml] as `300 ml` or, from one liter up, as `1,4 L`.
String formatVolume(int ml) {
  if (ml < 1000) return '$ml ml';
  final decimals = (ml % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  final liters = ml ~/ 1000;
  return decimals.isEmpty ? '$liters L' : '$liters,$decimals L';
}

final _mlPattern = RegExp(r'^\d{1,4}$');
final _litersPattern = RegExp(r'^(\d{1,4})(?:[.,](\d{1,3}))?$');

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
  }
  return isValidAmount(ml) ? ml : null;
}
