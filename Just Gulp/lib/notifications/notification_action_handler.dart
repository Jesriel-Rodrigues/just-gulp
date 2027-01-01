import '../data/repositories/drink_repository.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/services/home_widget_service.dart';
import '../domain/models/drink_entry.dart';
import '../domain/reminder_schedule.dart';
import 'show_on_home_widget.dart';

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
        final today = await _drinks.entriesOn(now);
        final total = totalOf(today);
        await showOnHomeWidget(_homeWidget, settings, total, now);
        await _reminders.updateTodaySummary(settings, total, now);
        await _reminders.syncReminders(
          settings,
          now,
          onlyChanges: true,
          quietUntil: quietUntil(
            settings,
            now,
            totalMl: total,
            lastDrinkAt: today.firstOrNull?.createdAt,
          ),
        );
      case snoozeActionId:
        await _reminders.snooze(await _settings.load(), now);
    }
  }

  /// Writes every notice and the home widget again, after the time zone, the
  /// clock or the language of the phone changed.
  Future<void> refresh(DateTime now) async {
    final settings = await _settings.load();
    final today = await _drinks.entriesOn(now);
    final total = totalOf(today);
    await showOnHomeWidget(_homeWidget, settings, total, now);
    await _reminders.syncReminders(
      settings,
      now,
      quietUntil: quietUntil(
        settings,
        now,
        totalMl: total,
        lastDrinkAt: today.firstOrNull?.createdAt,
      ),
    );
    await _reminders.cancelLateSummary(settings, now);
    // Read again: a notification button may have just added a drink.
    await _reminders.syncSummaries(settings, await _drinks.totalOn(now), now);
  }
}
