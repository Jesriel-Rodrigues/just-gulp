import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_preferences.dart';
import '../../domain/starter_amounts.dart';
import '../../domain/volume.dart';

/// The language code and measure of the notices.
typedef ShownTexts = ({String language, Measure measure});

abstract class PreferencesRepository {
  Future<AppPreferences> load();

  Future<void> save(AppPreferences preferences);

  /// What the app last wrote the notices in, or null before it first did.
  ///
  /// For the background, which may still see the old language of the phone.
  Future<ShownTexts?> loadShown();

  Future<void> saveShown(ShownTexts shown);
}

class PrefsPreferencesRepository implements PreferencesRepository {
  PrefsPreferencesRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _theme = 'theme';
  static const _language = 'language';
  static const _measure = 'measure';
  static const _shownLanguage = 'shownLanguage';
  static const _shownMeasure = 'shownMeasure';
  static const _quickAmounts = 'quickAmounts';
  static const _welcomeDone = 'welcomeDone';
  static const _healthConnect = 'healthConnect';

  /// Set once the stored amounts are only those the person chose. Earlier
  /// versions stored the starting ones too.
  static const _onlyChosen = 'onlyChosenQuickAmounts';

  @override
  Future<AppPreferences> load() async {
    const defaults = AppPreferences();
    final amounts = [
      for (final text
          in await _prefs.getStringList(_quickAmounts) ?? <String>[])
        if (int.tryParse(text) case final amount? when isValidAmount(amount))
          amount,
    ];
    final onlyChosen = await _prefs.getBool(_onlyChosen) ?? false;
    return AppPreferences(
      theme:
          AppTheme.values.asNameMap()[await _prefs.getString(_theme)] ??
          defaults.theme,
      language:
          LanguageChoice.values.asNameMap()[await _prefs.getString(
            _language,
          )] ??
          defaults.language,
      measure:
          MeasureChoice.values.asNameMap()[await _prefs.getString(_measure)] ??
          defaults.measure,
      quickAmounts:
          amounts.isEmpty ||
              !onlyChosen &&
                  listEquals(amounts, StarterAmounts.of(Measure.metric).quickMl)
          ? null
          : amounts,
      welcomeDone: await _prefs.getBool(_welcomeDone) ?? defaults.welcomeDone,
      healthConnect:
          await _prefs.getBool(_healthConnect) ?? defaults.healthConnect,
    );
  }

  @override
  Future<void> save(AppPreferences preferences) async {
    await _prefs.setString(_theme, preferences.theme.name);
    await _prefs.setString(_language, preferences.language.name);
    await _prefs.setString(_measure, preferences.measure.name);
    await _prefs.setBool(_welcomeDone, preferences.welcomeDone);
    await _prefs.setBool(_healthConnect, preferences.healthConnect);
    if (preferences.quickAmounts case final amounts?) {
      await _prefs.setStringList(_quickAmounts, [
        for (final amount in amounts) '$amount',
      ]);
    } else {
      await _prefs.remove(_quickAmounts);
    }
    await _prefs.setBool(_onlyChosen, true);
  }

  @override
  Future<ShownTexts?> loadShown() async {
    final language = await _prefs.getString(_shownLanguage);
    final measure = Measure.values
        .asNameMap()[await _prefs.getString(_shownMeasure)];
    return language == null || measure == null
        ? null
        : (language: language, measure: measure);
  }

  @override
  Future<void> saveShown(ShownTexts shown) async {
    await _prefs.setString(_shownLanguage, shown.language);
    await _prefs.setString(_shownMeasure, shown.measure.name);
  }
}
