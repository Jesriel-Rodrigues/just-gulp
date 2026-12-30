import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/reminder_repository.dart';
import 'package:just_gulp/data/services/notification_service.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';

import '../../testing/fakes/fake_notification_service.dart';
import '../../testing/localized_app.dart';

void main() {
  const settings = ReminderSettings();
  final now = DateTime(2026, 12, 29, 15, 30);
  late FakeNotificationService service;
  late ReminderRepository repository;

  setUp(() {
    service = FakeNotificationService();
    repository = ReminderRepository(service, ptTexts);
  });

  List<ScheduledNotice> reminders() => [
    for (final notice in service.scheduled.values)
      if (notice.repeatsDaily) notice,
  ];

  test('schedules 15 daily reminders with default amount', () async {
    await repository.syncReminders(settings, now);

    expect(reminders().length, 15);
    final first = service.scheduled[reminderBaseId]!;
    expect(first.title, 'Hora de beber água');
    expect(ptTexts.reminderPhrases, contains(first.body));
    expect(first.at, DateTime(2026, 12, 30, 8));
    expect(first.drinkAmountMl, 200);
    expect(first.expiresAfter, const Duration(hours: 1));
    expect(
      service.scheduled[reminderBaseId + 8]!.at,
      DateTime(2026, 12, 29, 16),
    );
  });

  test('neighbouring reminders and days have different phrases', () async {
    await repository.syncReminders(settings, now);
    final today = [for (final notice in reminders()) notice.body];
    for (var i = 1; i < today.length; i++) {
      expect(today[i], isNot(today[i - 1]));
    }

    await repository.syncReminders(settings, now.add(const Duration(days: 1)));
    final tomorrow = [for (final notice in reminders()) notice.body];
    for (var i = 0; i < today.length; i++) {
      expect(tomorrow[i], isNot(today[i]));
    }
  });

  test('fewer reminders cancels only unused ids', () async {
    await repository.syncReminders(settings, now);
    service.cancelled.clear();

    await repository.syncReminders(
      settings.copyWith(intervalMinutes: 120),
      now,
    );

    expect(reminders().length, 8);
    expect(service.cancelled, everyElement(greaterThan(reminderBaseId + 7)));
  });

  group('quiet for the rest of the day', () {
    final tomorrow = DateTime(2026, 12, 30);

    test('nothing more fires today, and every time fires tomorrow', () async {
      await repository.syncReminders(settings, now);

      await repository.syncReminders(settings, now, quietUntil: tomorrow);

      expect(
        [for (final notice in reminders()) notice.at],
        [for (var hour = 8; hour <= 22; hour++) DateTime(2026, 12, 30, hour)],
      );
    });

    test(
      'every reminder still repeats if the app is not opened again',
      () async {
        await repository.syncReminders(settings, now, quietUntil: tomorrow);

        expect(service.scheduled.length, 15);
        expect(reminders().length, 15);
      },
    );

    test('being cut short leaves no reminder twice', () async {
      await repository.syncReminders(settings, now);
      service
        ..scheduleCalls.clear()
        ..failsAfter = 3;

      await expectLater(
        repository.syncReminders(
          settings,
          now,
          quietUntil: tomorrow,
          onlyChanges: true,
        ),
        throwsStateError,
      );

      expect(service.scheduled.length, 15);
      expect({for (final notice in reminders()) notice.at.hour}, hasLength(15));
    });

    test('single notices left by the previous version are removed', () async {
      await service.schedule(
        ScheduledNotice(id: 4108, title: 'a', body: 'b', at: tomorrow),
      );

      await repository.syncReminders(settings, now, onlyChanges: true);

      expect(service.scheduled.containsKey(4108), isFalse);
    });

    test('ending it goes back to the daily reminders', () async {
      await repository.syncReminders(settings, now, quietUntil: tomorrow);
      await repository.syncReminders(settings, now);

      expect(service.scheduled.length, 15);
      expect(
        reminders().where((notice) => notice.at.day == now.day),
        hasLength(7),
      );
    });

    test('only the times before the limit are skipped', () async {
      await repository.syncReminders(
        settings,
        now,
        quietUntil: DateTime(2026, 12, 29, 16, 30),
      );

      final skipped = DateTime(2026, 12, 29, 16);
      final times = service.scheduled.values.map((notice) => notice.at);
      expect(times, isNot(contains(skipped)));
      expect(times, contains(DateTime(2026, 12, 29, 17)));
      expect(times, contains(DateTime(2026, 12, 30, 16)));
    });
  });

  test('disabled cancels all reminders and snooze, keeps summaries', () async {
    await repository.syncReminders(settings, now);
    await repository.syncSummaries(settings, 0, now);
    await repository.snooze(settings, now);

    await repository.syncReminders(settings.copyWith(enabled: false), now);

    expect(reminders(), isEmpty);
    expect(service.scheduled.containsKey(snoozeId), isFalse);
    expect(service.scheduled.length, 7);
  });

  test(
    'syncSummaries schedules today with total and next 6 days empty',
    () async {
      await repository.syncSummaries(settings, 1400, now);

      final notices = service.scheduled.values.toList()
        ..sort((a, b) => a.at.compareTo(b.at));
      expect(notices.length, 7);
      expect(notices.first.at, DateTime(2026, 12, 29, 21));
      expect(notices.first.title, 'Resumo de ter, 29 dez');
      expect(notices.last.title, 'Resumo de seg, 4 jan');
      expect(notices.first.body, 'Você bebeu 1,4 L de 2 L.');
      expect(notices.first.drinkAmountMl, isNull);
      expect(notices.first.expiresAfter, isNull);
      expect(notices.last.at, DateTime(2027, 1, 4, 21));
      expect(
        notices.skip(1).map((notice) => notice.body),
        everyElement('Nenhum registro de água.'),
      );
    },
  );

  test('summary celebrates a goal that was met', () async {
    await repository.syncSummaries(settings, 2100, now);

    expect(
      service.scheduled[summaryId(now)]!.body,
      'Meta batida! Você bebeu 2,1 L.',
    );
  });

  test(
    'onlyChanges leaves alone the reminders that are already right',
    () async {
      await repository.syncReminders(settings, now);
      service.scheduleCalls.clear();

      await repository.syncReminders(settings, now, onlyChanges: true);
      expect(service.scheduleCalls, isEmpty);

      await repository.syncReminders(
        settings,
        now,
        quietUntil: now.add(const Duration(minutes: 31)),
        onlyChanges: true,
      );
      expect(service.scheduleCalls, [reminderBaseId + 8]);

      service.scheduleCalls.clear();
      await repository.syncReminders(
        settings.copyWith(chosenAmountMl: 350),
        now,
        onlyChanges: true,
      );
      expect(service.scheduleCalls, hasLength(reminderTimes(settings).length));
    },
  );

  test(
    'onlyChanges leaves alone a reminder Android may still deliver',
    () async {
      await repository.syncReminders(settings, now);
      service.scheduleCalls.clear();
      final justAfter = DateTime(2026, 12, 29, 16, 2);

      await repository.syncReminders(settings, justAfter, onlyChanges: true);
      expect(service.scheduleCalls, isEmpty);

      // The same goes for one that was told yesterday to start today.
      await repository.syncReminders(
        settings,
        now,
        quietUntil: DateTime(2026, 12, 30),
      );
      service.scheduleCalls.clear();
      await repository.syncReminders(
        settings,
        justAfter.add(const Duration(days: 1)),
        onlyChanges: true,
      );
      expect(service.scheduleCalls, isNot(contains(reminderBaseId + 8)));
    },
  );

  test('without onlyChanges every reminder is scheduled again', () async {
    await repository.syncReminders(settings, now);
    service.scheduleCalls.clear();

    await repository.syncReminders(settings, now);

    expect(service.scheduleCalls, hasLength(reminderTimes(settings).length));
  });

  test('payload carries the amount and accepts the old format', () {
    final notice = ScheduledNotice(
      id: 1,
      title: 'a',
      body: 'b',
      at: now,
      drinkAmountMl: 350,
    );
    expect(drinkAmountOf(notice.payload), 350);
    expect(drinkAmountOf('200'), 200);
    expect(drinkAmountOf(null), isNull);
  });

  test('updateTodaySummary replaces only today', () async {
    await repository.syncSummaries(settings, 0, now);
    final before = Map.of(service.scheduled);

    await repository.updateTodaySummary(settings, 300, now);

    final today = summaryId(now);
    expect(service.scheduled[today]!.body, 'Você bebeu 300 ml de 2 L.');
    expect(service.scheduled.length, 7);
    for (final id in before.keys.where((id) => id != today)) {
      expect(service.scheduled[id], same(before[id]));
    }
  });

  test(
    'after summary time nothing is scheduled or cancelled for today',
    () async {
      final night = DateTime(2026, 12, 29, 21);

      await repository.updateTodaySummary(settings, 300, night);
      await repository.syncSummaries(settings, 300, night);

      expect(service.scheduled.containsKey(summaryId(night)), isFalse);
      expect(service.scheduled.length, 6);
      expect(service.cancelled, isEmpty);
    },
  );

  test('snooze schedules one notice 5 minutes ahead with buttons', () async {
    await repository.snooze(settings, now);
    await repository.snooze(settings, now.add(const Duration(minutes: 5)));

    final notice = service.scheduled.values.single;
    expect(notice.id, snoozeId);
    expect(notice.at, DateTime(2026, 12, 29, 15, 40));
    expect(notice.repeatsDaily, isFalse);
    expect(notice.drinkAmountMl, 200);

    await repository.cancelSnooze();
    expect(service.scheduled, isEmpty);
  });
}
