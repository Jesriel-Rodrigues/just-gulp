import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_preferences.dart';
import '../../domain/volume.dart';

abstract class PreferencesRepository {
  Future<AppPreferences> load();

  Future<void> save(AppPreferences preferences);
}

class PrefsPreferencesRepository implements PreferencesRepository {
  PrefsPreferencesRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _theme = 'theme';
  static const _language = 'language';
  static const _measure = 'measure';
  static const _amountsIn = 'amountsIn';
  static const _quickAmounts = 'quickAmounts';
  static const _welcomeDone = 'welcomeDone';
  static const _healthConnect = 'healthConnect';

  @override
  Future<AppPreferences> load() async {
    const defaults = AppPreferences();
    final amounts = [
      for (final text
          in await _prefs.getStringList(_quickAmounts) ?? <String>[])
        if (int.tryParse(text) case final amount? when isValidAmount(amount))
          amount,
    ];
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
      amountsIn:
          Measure.values.asNameMap()[await _prefs.getString(_amountsIn)] ??
          defaults.amountsIn,
      quickAmounts: amounts.isEmpty ? defaults.quickAmounts : amounts,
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
    await _prefs.setString(_amountsIn, preferences.amountsIn.name);
    await _prefs.setBool(_welcomeDone, preferences.welcomeDone);
    await _prefs.setBool(_healthConnect, preferences.healthConnect);
    await _prefs.setStringList(_quickAmounts, [
      for (final amount in preferences.quickAmounts) '$amount',
    ]);
  }
}
