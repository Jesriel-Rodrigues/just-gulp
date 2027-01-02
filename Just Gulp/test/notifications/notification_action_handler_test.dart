import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/reminder_repository.dart';
import 'package:just_gulp/data/services/notification_service.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:just_gulp/notifications/notification_action_handler.dart';

import '../../testing/fakes/fake_home_widget_service.dart';
import '../../testing/fakes/fake_notification_service.dart';
import '../../testing/fakes/fake_repositories.dart';
import '../../testing/localized_app.dart';

void main() {
  final now = DateTime(2026, 12, 29, 15, 30);
  late FakeDrinkRepository drinks;
  late FakeNotificationService service;
  late FakeHomeWidgetService homeWidget;
  late ReminderRepository reminders;
  late NotificationActionHandler handler;

  setUp(() {
    drinks = FakeDrinkRepository();
    service = FakeNotificationService();
    homeWidget = FakeHomeWidgetService();
    reminders = ReminderRepository(service, ptTexts);
    handler = NotificationActionHandler(
      drinks,
      FakeSettingsRepository(const ReminderSettings(chosenAmountMl: 250)),
      reminders,
      homeWidget,
    );
  });

  test('drink adds the amount shown on the button, updates summary and cancels snooze', () async {
    await drinks.add(500, now.subtract(const Duration(hours: 1)));
    await reminders.snooze(const ReminderSettings(), now);

    await handler.handle(drinkActionId, now, amountMl: 200);

    expect(await drinks.totalOn(now), 700);
    expect(
      service.scheduled[summaryId(now)]!.body,
      'Você bebeu 700 ml de 2 L.',
    );
    expect(service.scheduled.containsKey(snoozeId), isFalse);
  });

  test('drink that meets the goal ends the reminders of the day', () async {
    await drinks.add(1900, now.subtract(const Duration(hours: 1)));
    await reminders.syncReminders(const ReminderSettings(), now);

    await handler.handle(drinkActionId, now, amountMl: 200);

    expect(
      service.scheduled.values.where(
        (notice) => notice.drinkAmountMl != null && notice.at.day == now.day,
      ),
      isEmpty,
    );
    expect(
      service.scheduled.values.where((notice) => notice.repeatsDaily),
      hasLength(15),
    );
  });

  test('drink skips a reminder that is about to fire', () async {
    final justBefore = DateTime(2026, 12, 29, 15, 50);
    await handler.handle(drinkActionId, justBefore, amountMl: 200);

    final times = service.scheduled.values.map((notice) => notice.at);
    expect(times, isNot(contains(DateTime(2026, 12, 29, 16))));
    expect(times, contains(DateTime(2026, 12, 29, 17)));
  });

  test('drink shows the new total on the home widget', () async {
    await handler.handle(drinkActionId, now, amountMl: 200);

    expect(homeWidget.shown!.totalMl, 200);
    expect(homeWidget.shown!.day, now);
    expect(homeWidget.shown!.goalMl, 2000);
    expect(homeWidget.shown!.drinkAmountMl, 250);
  });

  test('home widget failing does not stop the notices', () async {
    homeWidget.failing = true;
    await handler.handle(drinkActionId, now, amountMl: 200);

    expect(
      service.scheduled[summaryId(now)]!.body,
      'Você bebeu 200 ml de 2 L.',
    );
  });

  test('drink saved elsewhere meanwhile is in the summary too', () async {
    final slow = service.slow = Completer<void>();
    final handled = handler.handle(drinkActionId, now, amountMl: 200);
    await pumpEventQueue();
    await drinks.add(300, now);
    slow.complete();
    await handled;

    expect(
      service.scheduled[summaryId(now)]!.body,
      'Você bebeu 500 ml de 2 L.',
    );
    expect(homeWidget.shown!.totalMl, 500);
  });

  test('drink without payload uses default amount', () async {
    await handler.handle(drinkActionId, now);

    expect(await drinks.totalOn(now), 250);
  });

  group('refresh', () {
    test('writes every notice and the widget again', () async {
      await drinks.add(500, now);

      await handler.refresh(now);

      final daily = service.scheduled.values.where((n) => n.repeatsDaily);
      expect(daily, hasLength(15));
      expect(
        service.scheduled[summaryId(now)]!.body,
        'Você bebeu 500 ml de 2 L.',
      );
      expect(
        service.scheduled.keys.where((id) => id >= 2000 && id < 2007),
        hasLength(7),
      );
      expect(homeWidget.shown!.totalMl, 500);
    });

    test('keeps today quiet once the goal was met', () async {
      await drinks.add(2000, now);

      await handler.refresh(now);

      expect(
        service.scheduled.values.where(
          (notice) => notice.repeatsDaily && notice.at.day == now.day,
        ),
        isEmpty,
      );
    });

    test('drops a summary that would fire after its time', () async {
      // As scheduled before moving to a time zone ahead.
      final later = now.add(const Duration(hours: 9));
      service.scheduled[summaryId(now)] = ScheduledNotice(
        id: summaryId(now),
        title: '',
        body: '',
        at: later,
      );

      await handler.refresh(DateTime(2026, 12, 29, 22, 30));

      expect(service.scheduled.containsKey(summaryId(now)), isFalse);
    });

    test('leaves a summary already delivered on the shade', () async {
      await handler.refresh(DateTime(2026, 12, 29, 22, 30));

      expect(service.cancelled, isNot(contains(summaryId(now))));
    });

    test('counts a drink logged while it was writing', () async {
      final slow = service.slow = Completer<void>();
      final refreshed = handler.refresh(now);
      await pumpEventQueue();
      await drinks.add(300, now);
      slow.complete();
      await refreshed;

      expect(
        service.scheduled[summaryId(now)]!.body,
        'Você bebeu 300 ml de 2 L.',
      );
    });

    test('stays quiet when the goal is met while it was writing', () async {
      final slow = service.slow = Completer<void>();
      final refreshed = handler.refresh(now);
      await pumpEventQueue();
      await drinks.add(2000, now);
      slow.complete();
      await refreshed;

      expect(
        service.scheduled.values.where(
          (notice) => notice.repeatsDaily && notice.at.day == now.day,
        ),
        isEmpty,
      );
    });

    test('keeps the summaries missed while the phone was off', () async {
      await drinks.add(500, now);
      await handler.refresh(now);
      final missed = service.scheduled[summaryId(now)]!;

      for (final startedAt in [
        DateTime(2026, 12, 29, 22, 20),
        DateTime(2026, 12, 30, 7),
      ]) {
        await handler.refresh(startedAt);

        expect(service.scheduled[summaryId(now)], same(missed));
      }
      expect(service.scheduled[summaryId(DateTime(2026, 12, 30))]!.at.day, 30);
    });

    test('a snooze never waits longer after the clock went back', () async {
      await reminders.snooze(const ReminderSettings(), now);
      final earlier = now.subtract(const Duration(hours: 3));

      await handler.refresh(earlier);

      expect(
        service.scheduled[snoozeId]!.at,
        earlier.add(const Duration(minutes: 5)),
      );
    });

    test('a snooze changes language and keeps its time', () async {
      await reminders.snooze(const ReminderSettings(), now);
      final english = NotificationActionHandler(
        drinks,
        FakeSettingsRepository(const ReminderSettings()),
        ReminderRepository(service, enTexts),
        homeWidget,
      );

      await english.refresh(now.add(const Duration(minutes: 1)));

      final snooze = service.scheduled[snoozeId]!;
      expect(snooze.title, enTexts.l10n.reminderTitle);
      expect(snooze.at, now.add(const Duration(minutes: 5)));
    });

    test('leaves a snooze about to fire alone', () async {
      await reminders.snooze(const ReminderSettings(), now);
      final snooze = service.scheduled[snoozeId];

      await handler.refresh(now.add(const Duration(minutes: 4, seconds: 55)));

      expect(service.scheduled[snoozeId], same(snooze));
    });

    test('creates no snooze', () async {
      await handler.refresh(now);

      expect(service.scheduled.containsKey(snoozeId), isFalse);
    });

    test('adds no drink', () async {
      await handler.refresh(now);

      expect(drinks.entries, isEmpty);
    });
  });

  test('snooze schedules in 5 minutes and adds nothing', () async {
    await handler.handle(snoozeActionId, now, amountMl: 200);

    expect(
      service.scheduled[snoozeId]!.at,
      now.add(const Duration(minutes: 5)),
    );
    expect(drinks.entries, isEmpty);
  });

  test('unknown action does nothing', () async {
    await handler.handle(null, now);
    await handler.handle('other', now);

    expect(drinks.entries, isEmpty);
    expect(service.scheduled, isEmpty);
    expect(service.cancelled, isEmpty);
  });
}
