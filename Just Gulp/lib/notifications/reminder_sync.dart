import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/providers.dart';
import '../config/texts_provider.dart';
import '../data/repositories/settings_repository.dart';
import '../domain/models/drink_entry.dart';
import '../domain/models/reminder_settings.dart';
import '../domain/reminder_schedule.dart';
import '../ui/core/preferences_view_model.dart';
import '../ui/core/report_failure.dart';
import 'show_on_home_widget.dart';

final reminderSyncProvider = Provider<ReminderSync>(ReminderSync.new);

/// Keeps scheduled notices and the home widget in line with the saved settings and drinks.
///
/// Requests run one at a time, so overlapping changes cannot leave a mix of
/// old and new times scheduled.
class ReminderSync {
  ReminderSync(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  Future<void> syncAll() => _enqueue(_syncAll);

  /// Fails only when [settings] were not saved. Returns whether the notices
  /// were updated too.
  Future<bool> saveSettings(ReminderSettings settings) {
    // The amounts are in the measure of now, which may change while waiting.
    final repository = _ref.read(settingsRepositoryProvider);
    return _enqueue(() => _saveSettings(repository, settings));
  }

  Future<bool> _saveSettings(
    SettingsRepository repository,
    ReminderSettings settings,
  ) async {
    final previous = await repository.load();
    await repository.save(settings);
    try {
      if (settings.summaryMinutes != previous.summaryMinutes) {
        await _ref
            .read(reminderRepositoryProvider)
            .cancelTodaySummary(_ref.read(clockProvider)());
      }
      await _syncAll();
      return true;
    } catch (error, stack) {
      reportFailure(error, stack);
      return false;
    }
  }

  Future<void> drinkAdded() => _enqueue(() async {
    await _ref.read(reminderRepositoryProvider).cancelSnooze();
    await _syncToday();
  });

  /// After any other change to the drinks.
  Future<void> drinksChanged() => _enqueue(_syncToday);

  Future<T> _enqueue<T>(Future<T> Function() task) {
    final result = _last.then((_) => _languageKnown()).then((_) => task());
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// The notices are written in the language chosen in the preferences.
  Future<void> _languageKnown() async {
    try {
      await _ref.read(preferencesProvider.future);
    } catch (_) {
      // Then the notices follow the language of the phone.
    }
  }

  Future<void> _showOnHomeWidget() async {
    final now = _ref.read(clockProvider)();
    await showOnHomeWidget(
      _ref.read(homeWidgetServiceProvider),
      await _ref.read(settingsRepositoryProvider).load(),
      await _ref.read(drinkRepositoryProvider).totalOn(now),
      now,
    );
  }

  Future<void> _saveShown() async {
    final texts = _ref.read(textsProvider);
    try {
      await _ref.read(preferencesRepositoryProvider).saveShown((
        language: texts.l10n.localeName,
        measure: texts.measure,
      ));
    } catch (error, stack) {
      // The notices matter more.
      reportFailure(error, stack);
    }
  }

  Future<void> _syncAll() async {
    await _saveShown();
    await _showOnHomeWidget();
    // Also picks up a time zone change made while the app was open.
    await _ref.read(notificationServiceProvider).init();
    final now = _ref.read(clockProvider)();
    final settings = await _ref.read(settingsRepositoryProvider).load();
    final reminders = _ref.read(reminderRepositoryProvider);
    await _syncReminders(settings, now);
    // Read last: a notification button may have just added a drink.
    final total = await _ref.read(drinkRepositoryProvider).totalOn(now);
    await reminders.syncSummaries(settings, total, now);
  }

  /// The total decides which reminders are left today, besides the summary.
  Future<void> _syncToday() async {
    await _showOnHomeWidget();
    final now = _ref.read(clockProvider)();
    final settings = await _ref.read(settingsRepositoryProvider).load();
    await _ref
        .read(reminderRepositoryProvider)
        .updateTodaySummary(
          settings,
          await _ref.read(drinkRepositoryProvider).totalOn(now),
          now,
        );
    await _syncReminders(settings, now, onlyChanges: true);
  }

  Future<void> _syncReminders(
    ReminderSettings settings,
    DateTime now, {
    bool onlyChanges = false,
  }) async {
    final today = await _ref.read(drinkRepositoryProvider).entriesOn(now);
    await _ref
        .read(reminderRepositoryProvider)
        .syncReminders(
          settings,
          now,
          onlyChanges: onlyChanges,
          quietUntil: quietUntil(
            settings,
            now,
            totalMl: totalOf(today),
            lastDrinkAt: today.firstOrNull?.createdAt,
          ),
        );
  }
}
