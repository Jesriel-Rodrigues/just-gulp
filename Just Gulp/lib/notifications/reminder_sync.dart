import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/providers.dart';
import '../domain/models/reminder_settings.dart';

final reminderSyncProvider = Provider<ReminderSync>(ReminderSync.new);

/// Keeps scheduled notices in line with the saved settings and drinks.
///
/// Requests run one at a time, so overlapping changes cannot leave a mix of
/// old and new times scheduled.
class ReminderSync {
  ReminderSync(this._ref);

  final Ref _ref;
  Future<void> _last = Future.value();

  Future<void> syncAll() => _enqueue(_syncAll);

  Future<void> saveSettings(ReminderSettings settings) => _enqueue(() async {
    final repository = _ref.read(settingsRepositoryProvider);
    final previous = await repository.load();
    await repository.save(settings);
    if (settings.summaryMinutes != previous.summaryMinutes) {
      await _ref
          .read(reminderRepositoryProvider)
          .cancelTodaySummary(_ref.read(clockProvider)());
    }
    await _syncAll();
  });

  Future<void> drinkAdded() => _enqueue(() async {
    await _ref.read(reminderRepositoryProvider).cancelSnooze();
    await _updateTodaySummary();
  });

  Future<void> updateTodaySummary() => _enqueue(_updateTodaySummary);

  Future<void> _enqueue(Future<void> Function() task) {
    final result = _last.then((_) => task());
    _last = result.catchError((_) {});
    return result;
  }

  Future<void> _syncAll() async {
    // Also picks up a time zone change made while the app was open.
    await _ref.read(notificationServiceProvider).init();
    final now = _ref.read(clockProvider)();
    final settings = await _ref.read(settingsRepositoryProvider).load();
    final reminders = _ref.read(reminderRepositoryProvider);
    await reminders.syncReminders(settings, now);
    // Read last: a notification button may have just added a drink.
    final total = await _ref.read(drinkRepositoryProvider).totalOn(now);
    await reminders.syncSummaries(settings, total, now);
  }

  Future<void> _updateTodaySummary() async {
    final now = _ref.read(clockProvider)();
    await _ref
        .read(reminderRepositoryProvider)
        .updateTodaySummary(
          await _ref.read(settingsRepositoryProvider).load(),
          await _ref.read(drinkRepositoryProvider).totalOn(now),
          now,
        );
  }
}
