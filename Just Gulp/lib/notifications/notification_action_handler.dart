import '../data/repositories/drink_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';

const drinkActionId = 'drink';
const snoozeActionId = 'snooze';

/// Port the screen listens on to reload after a change made in the background.
const drinksChangedPort = 'just_gulp_drinks_changed';

class NotificationActionHandler {
  NotificationActionHandler(this._drinks, this._settings, this._reminders);

  final DrinkRepository _drinks;
  final SettingsRepository _settings;
  final ReminderRepository _reminders;

  /// [amountMl] is the amount the tapped button was showing.
  Future<void> handle(String? actionId, DateTime now, {int? amountMl}) async {
    switch (actionId) {
      case drinkActionId:
        final settings = await _settings.load();
        await _drinks.add(amountMl ?? settings.defaultAmountMl, now);
        await _reminders.cancelSnooze();
        await _reminders.updateTodaySummary(
          settings,
          await _drinks.totalOn(now),
          now,
        );
      case snoozeActionId:
        await _reminders.snooze(await _settings.load(), now);
    }
  }
}
