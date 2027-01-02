import 'package:material_ui/material_ui.dart';

import '../../domain/models/drink_entry.dart';
import '../../l10n/app_localizations.dart';

extension DrinkKindLook on DrinkKind {
  IconData get icon => switch (this) {
    DrinkKind.water => Icons.water_drop_outlined,
    DrinkKind.coffee => Icons.coffee_outlined,
    DrinkKind.tea => Icons.emoji_food_beverage_outlined,
    DrinkKind.juice => Icons.blender_outlined,
    DrinkKind.milk => Icons.local_drink_outlined,
    DrinkKind.soda => Icons.bubble_chart_outlined,
  };

  /// The same on both themes, like the drink itself.
  Color get color => switch (this) {
    DrinkKind.water => const Color(0xFF1784B8),
    DrinkKind.coffee => const Color(0xFF7B4B2E),
    DrinkKind.tea => const Color(0xFF8CC152),
    DrinkKind.juice => const Color(0xFFFF9F2E),
    DrinkKind.milk => const Color(0xFFFFF3DC),
    DrinkKind.soda => const Color(0xFFC93A4B),
  };

  /// For the icon over [color].
  Color get onColor => switch (this) {
    DrinkKind.water || DrinkKind.coffee || DrinkKind.soda => Colors.white,
    DrinkKind.tea ||
    DrinkKind.juice ||
    DrinkKind.milk => const Color(0xFF06344A),
  };

  String label(AppLocalizations l10n) => switch (this) {
    DrinkKind.water => l10n.water,
    DrinkKind.coffee => l10n.coffee,
    DrinkKind.tea => l10n.tea,
    DrinkKind.juice => l10n.juice,
    DrinkKind.milk => l10n.milk,
    DrinkKind.soda => l10n.soda,
  };
}

/// The icon of a drink in a circle of its color.
class DrinkBadge extends StatelessWidget {
  const DrinkBadge(this.kind, {super.key, this.size = 40});

  final DrinkKind kind;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(color: kind.color, shape: BoxShape.circle),
      child: Icon(kind.icon, color: kind.onColor, size: size * 0.6),
    ),
  );
}
