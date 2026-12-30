import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/reminder_repository.dart';
import 'package:just_gulp/data/services/notification_service.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_phrases.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';

import '../../testing/fakes/fake_notification_service.dart';

void main() {
  const settings = ReminderSettings();
  final now = DateTime(2026, 12, 29, 15, 30);
  late FakeNotificationService service;
  late ReminderRepository repository;

  setUp(() {
    service = FakeNotificationService();
    repository = ReminderRepository(service);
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
    expect(reminderPhrases, contains(first.body));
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
      expect(notices.first.title, 'Resumo do dia');
      expect(notices.first.body, 'Você bebeu 1,4 L hoje.');
      expect(notices.first.drinkAmountMl, isNull);
      expect(notices.first.expiresAfter, isNull);
      expect(notices.last.at, DateTime(2027, 1, 4, 21));
      expect(
        notices.skip(1).map((notice) => notice.body),
        everyElement('Nenhum registro de água hoje.'),
      );
    },
  );

  test('updateTodaySummary replaces only today', () async {
    await repository.syncSummaries(settings, 0, now);
    final before = Map.of(service.scheduled);

    await repository.updateTodaySummary(settings, 300, now);

    final today = summaryId(now);
    expect(service.scheduled[today]!.body, 'Você bebeu 300 ml hoje.');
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
