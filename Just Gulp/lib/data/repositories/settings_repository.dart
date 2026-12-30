import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/reminder_settings.dart';

abstract class SettingsRepository {
  Future<ReminderSettings> load();

  /// Throws [ArgumentError] when [settings] is not valid.
  Future<void> save(ReminderSettings settings);
}

/// Uses the uncached preferences API, so the background isolate and the screen
/// always read the same values.
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _enabled = 'enabled';
  static const _start = 'startMinutes';
  static const _end = 'endMinutes';
  static const _interval = 'intervalMinutes';
  static const _defaultAmount = 'defaultAmountMl';
  static const _summary = 'summaryMinutes';
  static const _dailyGoal = 'dailyGoalMl';
  static const _stopAtGoal = 'stopAtGoal';
  static const _skipAfterDrink = 'skipAfterDrink';
  static const _pausedUntil = 'pausedUntil';

  @override
  Future<ReminderSettings> load() async {
    const defaults = ReminderSettings();
    final settings = ReminderSettings(
      enabled: await _prefs.getBool(_enabled) ?? defaults.enabled,
      startMinutes: await _prefs.getInt(_start) ?? defaults.startMinutes,
      endMinutes: await _prefs.getInt(_end) ?? defaults.endMinutes,
      intervalMinutes:
          await _prefs.getInt(_interval) ?? defaults.intervalMinutes,
      defaultAmountMl:
          await _prefs.getInt(_defaultAmount) ?? defaults.defaultAmountMl,
      summaryMinutes: await _prefs.getInt(_summary) ?? defaults.summaryMinutes,
      dailyGoalMl: await _prefs.getInt(_dailyGoal) ?? defaults.dailyGoalMl,
      stopAtGoal: await _prefs.getBool(_stopAtGoal) ?? defaults.stopAtGoal,
      skipAfterDrink:
          await _prefs.getBool(_skipAfterDrink) ?? defaults.skipAfterDrink,
      pausedUntil: switch (await _prefs.getInt(_pausedUntil)) {
        final millis? => DateTime.fromMillisecondsSinceEpoch(millis),
        null => null,
      },
    );
    return settings.isValid ? settings : defaults;
  }

  @override
  Future<void> save(ReminderSettings settings) async {
    if (!settings.isValid) throw ArgumentError.value(settings, 'settings');
    await _prefs.setBool(_enabled, settings.enabled);
    await _prefs.setInt(_start, settings.startMinutes);
    await _prefs.setInt(_end, settings.endMinutes);
    await _prefs.setInt(_interval, settings.intervalMinutes);
    await _prefs.setInt(_defaultAmount, settings.defaultAmountMl);
    await _prefs.setInt(_summary, settings.summaryMinutes);
    await _prefs.setInt(_dailyGoal, settings.dailyGoalMl);
    await _prefs.setBool(_stopAtGoal, settings.stopAtGoal);
    await _prefs.setBool(_skipAfterDrink, settings.skipAfterDrink);
    if (settings.pausedUntil case final until?) {
      await _prefs.setInt(_pausedUntil, until.millisecondsSinceEpoch);
    } else {
      await _prefs.remove(_pausedUntil);
    }
  }
}
