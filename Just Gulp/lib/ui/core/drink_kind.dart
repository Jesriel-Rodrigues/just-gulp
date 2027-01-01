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

  String label(AppLocalizations l10n) => switch (this) {
    DrinkKind.water => l10n.water,
    DrinkKind.coffee => l10n.coffee,
    DrinkKind.tea => l10n.tea,
    DrinkKind.juice => l10n.juice,
    DrinkKind.milk => l10n.milk,
    DrinkKind.soda => l10n.soda,
  };
}
