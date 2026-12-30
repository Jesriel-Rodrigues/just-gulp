import 'dart:ui';

import '../../domain/models/app_preferences.dart';
import '../../domain/starter_amounts.dart';
import '../../domain/volume.dart';
import '../../l10n/language.dart';
import 'preferences_repository.dart';
import 'settings_repository.dart';

/// Loads the preferences. When the phone changed to a language with another
/// measure, also switches to it.
Future<AppPreferences> loadPreferences(
  PreferencesRepository preferencesRepository,
  SettingsRepository settingsRepository,
  List<Locale> phoneLocales,
) async {
  final preferences = await preferencesRepository.load();
  final measure = measureFor(preferences, phoneLocales);
  return preferences.amountsIn == measure
      ? preferences
      : switchMeasure(
          preferences,
          measure,
          preferencesRepository,
          settingsRepository,
        );
}

/// Saves [preferences] with the amounts the app started with replaced by the
/// ones of [measure]. The amounts the person chose stay as they are.
Future<AppPreferences> switchMeasure(
  AppPreferences preferences,
  Measure measure,
  PreferencesRepository preferencesRepository,
  SettingsRepository settingsRepository,
) async {
  final from = StarterAmounts.of(preferences.amountsIn);
  final to = StarterAmounts.of(measure);
  final next = preferences.copyWith(
    amountsIn: measure,
    quickAmounts: {
      for (final amount in preferences.quickAmounts)
        switch (from.quickMl.indexOf(amount)) {
          -1 => amount,
          final index => to.quickMl[index],
        },
    }.toList()..sort(),
  );
  await preferencesRepository.save(next);

  final settings = await settingsRepository.load();
  final moved = settings.copyWith(
    dailyGoalMl: settings.dailyGoalMl == from.goalMl
        ? to.goalMl
        : settings.dailyGoalMl,
    defaultAmountMl: settings.defaultAmountMl == from.drinkMl
        ? to.drinkMl
        : settings.defaultAmountMl,
  );
  if (moved != settings) await settingsRepository.save(moved);
  return next;
}
