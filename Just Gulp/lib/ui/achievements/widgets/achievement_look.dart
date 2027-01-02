import 'package:material_ui/material_ui.dart';

import '../../../domain/achievements.dart';
import '../../../domain/volume.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_texts.dart';

extension AchievementLook on Achievement {
  IconData get icon => switch (this) {
    Achievement.firstDrink => Icons.water_drop,
    Achievement.firstGoal => Icons.flag,
    Achievement.streak3 ||
    Achievement.streak7 ||
    Achievement.streak30 ||
    Achievement.streak100 => Icons.local_fire_department,
    Achievement.liters10 ||
    Achievement.liters50 ||
    Achievement.liters100 => Icons.waves,
  };

  String title(AppLocalizations l10n) => switch (this) {
    Achievement.firstDrink => l10n.firstDrink,
    Achievement.firstGoal => l10n.firstGoal,
    _ when count == AchievementCount.liters => l10n.litersDrunk(target),
    _ => l10n.streak(target),
  };

  /// How far it is, empty when there is nothing to count yet.
  String progress(DrinkRecord record, AppTexts texts) => switch (count) {
    _ when target == 1 => '',
    AchievementCount.drinks => '',
    AchievementCount.daysOnGoal => texts.l10n.daysOf(
      record.streak.current,
      target,
    ),
    // Down to tenths, never to a total that looks complete.
    AchievementCount.liters => texts.l10n.litersOf(
      formatVolume(
        record.totalMl ~/ 100 * 100,
        decimalSeparator: texts.decimalSeparator,
      ),
      target,
    ),
  };
}

extension ChallengeLook on Challenge {
  IconData get icon => switch (this) {
    Challenge.weekOnGoal => Icons.flag_outlined,
    Challenge.weekWithoutSoda => Icons.no_drinks_outlined,
    Challenge.earlyMornings => Icons.wb_sunny_outlined,
  };

  String title(AppLocalizations l10n) => switch (this) {
    Challenge.weekOnGoal => l10n.weekOnGoal,
    Challenge.weekWithoutSoda => l10n.weekWithoutSoda,
    Challenge.earlyMornings => l10n.earlyMornings,
  };

  String description(AppLocalizations l10n) => switch (this) {
    Challenge.weekOnGoal => l10n.weekOnGoalHint,
    Challenge.weekWithoutSoda => l10n.weekWithoutSodaHint,
    Challenge.earlyMornings => l10n.earlyMorningsHint,
  };
}
