import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/reminder_settings.dart';
import '../../domain/starter_amounts.dart';
import '../../domain/volume.dart';

abstract class SettingsRepository {
  Future<ReminderSettings> load();

  /// Throws [ArgumentError] when [settings] is not valid.
  Future<void> save(ReminderSettings settings);
}

/// Uses the uncached preferences API, so the background isolate and the screen
/// always read the same values.
class PrefsSettingsRepository implements SettingsRepository {
  PrefsSettingsRepository(this._prefs, Measure measure)
    : _starter = StarterAmounts.of(measure);

  final SharedPreferencesAsync _prefs;

  /// The amounts that stand for "never changed". They are not stored.
  final StarterAmounts _starter;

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
    final defaults = ReminderSettings(
      defaultAmountMl: _starter.drinkMl,
      dailyGoalMl: _starter.goalMl,
    );
    // Earlier versions stored the starting amounts too.
    final old = StarterAmounts.of(Measure.metric);
    final drinkMl = await _prefs.getInt(_defaultAmount);
    final goalMl = await _prefs.getInt(_dailyGoal);
    final settings = ReminderSettings(
      enabled: await _prefs.getBool(_enabled) ?? defaults.enabled,
      startMinutes: await _prefs.getInt(_start) ?? defaults.startMinutes,
      endMinutes: await _prefs.getInt(_end) ?? defaults.endMinutes,
      intervalMinutes:
          await _prefs.getInt(_interval) ?? defaults.intervalMinutes,
      defaultAmountMl: drinkMl == null || drinkMl == old.drinkMl
          ? defaults.defaultAmountMl
          : drinkMl,
      summaryMinutes: await _prefs.getInt(_summary) ?? defaults.summaryMinutes,
      dailyGoalMl: goalMl == null || goalMl == old.goalMl
          ? defaults.dailyGoalMl
          : goalMl,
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
    await _saveAmount(
      _defaultAmount,
      settings.defaultAmountMl,
      _starter.drinkMl,
    );
    await _prefs.setInt(_summary, settings.summaryMinutes);
    await _saveAmount(_dailyGoal, settings.dailyGoalMl, _starter.goalMl);
    await _prefs.setBool(_stopAtGoal, settings.stopAtGoal);
    await _prefs.setBool(_skipAfterDrink, settings.skipAfterDrink);
    if (settings.pausedUntil case final until?) {
      await _prefs.setInt(_pausedUntil, until.millisecondsSinceEpoch);
    } else {
      await _prefs.remove(_pausedUntil);
    }
  }

  Future<void> _saveAmount(String key, int ml, int starterMl) =>
      ml == starterMl ? _prefs.remove(key) : _prefs.setInt(key, ml);
}
