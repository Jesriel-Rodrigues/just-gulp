import '../data/repositories/drink_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/home_widget_service.dart';
import 'show_on_home_widget.dart';
import 'write_reminders.dart';

const drinkActionId = 'drink';
const snoozeActionId = 'snooze';

/// Port the screen listens on to reload after a change made in the background.
const drinksChangedPort = 'just_gulp_drinks_changed';

class NotificationActionHandler {
  NotificationActionHandler(
    this._drinks,
    this._settings,
    this._reminders,
    this._homeWidget,
  );

  final DrinkRepository _drinks;
  final SettingsRepository _settings;
  final ReminderRepository _reminders;
  final HomeWidgetService _homeWidget;

  /// [amountMl] is the amount the tapped button was showing.
  Future<void> handle(String? actionId, DateTime now, {int? amountMl}) async {
    switch (actionId) {
      case drinkActionId:
        final settings = await _settings.load();
        await _drinks.add(amountMl ?? settings.defaultAmountMl, now);
        await _reminders.cancelSnooze();
        // Another isolate may save a drink meanwhile, and write its total first.
        for (
          int? shown, total = await _drinks.totalOn(now);
          total != shown;
          total = await _drinks.totalOn(now)
        ) {
          await showOnHomeWidget(_homeWidget, settings, total!, now);
          await _reminders.updateTodaySummary(settings, total, now);
          shown = total;
        }
        await writeReminders(
          _reminders,
          _drinks,
          settings,
          now,
          onlyChanges: true,
        );
      case snoozeActionId:
        await _reminders.snooze(await _settings.load(), now);
    }
  }

  /// Writes every notice and the home widget again, after the time zone, the
  /// clock or the language of the phone changed.
  Future<void> refresh(DateTime now) async {
    final settings = await _settings.load();
    await showOnHomeWidget(
      _homeWidget,
      settings,
      await _drinks.totalOn(now),
      now,
    );
    await _reminders.rewriteSnooze(settings, now);
    await writeReminders(_reminders, _drinks, settings, now);
    await _reminders.cancelMisplacedSummary(settings, now);
    // Read again: a notification button may have just added a drink.
    await _reminders.syncSummaries(
      settings,
      await _drinks.totalOn(now),
      now,
      keepMissed: true,
    );
  }
}
