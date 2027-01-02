import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/config/providers.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:just_gulp/notifications/notification_action_handler.dart';
import 'package:just_gulp/notifications/reminder_sync.dart';
import 'package:just_gulp/ui/today/view_models/today_view_model.dart';

import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;
  late ProviderContainer container;

  setUp(() async {
    env = TestEnvironment();
    container = ProviderContainer.test(overrides: env.overrides);
    await container.read(todayViewModelProvider.future);
  });

  TodayViewModel viewModel() => container.read(todayViewModelProvider.notifier);
  TodayState state() => container.read(todayViewModelProvider).requireValue;
  String todaySummary() =>
      env.notifications.scheduled[summaryId(env.now)]!.body;

  test('add updates total, summary and cancels snooze', () async {
    await container
        .read(reminderRepositoryProvider)
        .snooze(const ReminderSettings(), env.now);

    await viewModel().add(300);
    await viewModel().add(500);

    expect(state().totalMl, 800);
    expect(state().entries.map((entry) => entry.amountMl), [500, 300]);
    expect(todaySummary(), 'Você bebeu 800 ml de 2 L.');
    expect(env.notifications.scheduled.containsKey(snoozeId), isFalse);
  });

  test(
    'a drink from yesterday changes neither the total nor the snooze',
    () async {
      await container
          .read(reminderRepositoryProvider)
          .snooze(const ReminderSettings(), env.now);

      await viewModel().add(300, at: DateTime(2026, 12, 28, 23));

      expect(state().totalMl, 0);
      expect(todaySummary(), 'Nenhum registro de água.');
      expect(env.notifications.scheduled.containsKey(snoozeId), isTrue);
    },
  );

  test('reminders stop at the goal and return when it is undone', () async {
    bool hasMoreToday() => env.notifications.scheduled.values.any(
      (notice) => notice.drinkAmountMl != null && notice.at.day == env.now.day,
    );
    await viewModel().add(500);
    expect(hasMoreToday(), isTrue);

    await viewModel().add(1500);
    expect(hasMoreToday(), isFalse);

    await viewModel().delete(state().entries.first);
    expect(hasMoreToday(), isTrue);
  });

  test('a drink right before a reminder skips only that one', () async {
    env.now = DateTime(2026, 12, 29, 15, 45);
    List<int> hoursToday() => [
      for (final notice in env.notifications.scheduled.values)
        if (notice.drinkAmountMl != null && notice.at.day == env.now.day)
          notice.at.hour,
    ]..sort();

    await viewModel().add(300);
    expect(hoursToday(), [17, 18, 19, 20, 21, 22]);

    await viewModel().delete(state().entries.single);
    expect(hoursToday().first, 16);
  });

  test('a drink that was saved is never reported as not saved', () async {
    var saved = 0;
    env.drinks.failingReads = 1;

    final result = await viewModel().add(300, onSaved: () => saved++);

    expect(result, ChangeResult.done);
    expect(saved, 1);
    expect(env.drinks.entries, hasLength(1));
    expect(todaySummary(), 'Você bebeu 300 ml de 2 L.');
    expect((await container.read(todayViewModelProvider.future)).totalMl, 300);
  });

  test('delete updates total and summary', () async {
    await viewModel().add(300);

    await viewModel().delete(state().entries.single);

    expect(state().totalMl, 0);
    expect(state().entries, isEmpty);
    expect(todaySummary(), 'Nenhum registro de água.');
  });

  test('restore brings the entry back at its own time', () async {
    await viewModel().add(300);
    final entry = state().entries.single;
    env.now = env.now.add(const Duration(minutes: 1));
    await viewModel().delete(entry);

    await viewModel().restore(entry);

    expect(state().entries.single.amountMl, 300);
    expect(state().entries.single.createdAt, entry.createdAt);
    expect(todaySummary(), 'Você bebeu 300 ml de 2 L.');
  });

  test('bringing back a deleted drink keeps what it was', () async {
    await viewModel().add(300, kind: DrinkKind.juice);
    final entry = state().entries.single;
    await viewModel().delete(entry);

    await viewModel().restore(entry);

    expect(state().entries.single.kind, DrinkKind.juice);
    expect(state().totalMl, 300);
  });

  test('message on drinks port refreshes', () async {
    await env.drinks.add(200, env.now);
    expect(state().totalMl, 0);

    IsolateNameServer.lookupPortByName(drinksChangedPort)!.send(null);
    await pumpEventQueue();

    expect(state().totalMl, 200);
    // A sync running at the same time may have used the old total.
    expect(todaySummary(), 'Você bebeu 200 ml de 2 L.');
  });

  test('leaves the notices alone while the app is not on screen', () async {
    env.visible = false;
    await env.drinks.add(200, env.now);
    env.notifications.scheduleCalls.clear();

    IsolateNameServer.lookupPortByName(drinksChangedPort)!.send(null);
    await pumpEventQueue();

    expect(state().totalMl, 200);
    expect(env.notifications.scheduleCalls, isEmpty);
  });

  test('a sync still running counts a drink saved off screen', () async {
    final slow = env.notifications.slow = Completer<void>();
    final synced = container.read(reminderSyncProvider).syncAll();
    await pumpEventQueue();
    env.visible = false;
    await env.drinks.add(2000, env.now);
    slow.complete();
    await synced;

    expect(
      env.notifications.scheduled.values.where(
        (notice) => notice.repeatsDaily && notice.at.day == env.now.day,
      ),
      isEmpty,
    );
  });

  test('refresh after midnight shows 0 ml', () async {
    await viewModel().add(300);

    env.now = DateTime(2026, 12, 30, 0, 1);
    await viewModel().refresh();

    expect(state().totalMl, 0);
    expect(state().entries, isEmpty);
  });
}
