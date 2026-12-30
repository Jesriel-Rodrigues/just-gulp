import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:just_gulp/ui/settings/view_models/settings_view_model.dart';

import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;
  late ProviderContainer container;

  setUp(() async {
    env = TestEnvironment();
    container = ProviderContainer.test(overrides: env.overrides);
    await container.read(settingsViewModelProvider.future);
  });

  SettingsViewModel viewModel() =>
      container.read(settingsViewModelProvider.notifier);
  ReminderSettings state() =>
      container.read(settingsViewModelProvider).requireValue;
  int reminderCount() => env.notifications.scheduled.values
      .where((notice) => notice.repeatsDaily)
      .length;

  test('valid change saves and resyncs reminders and summaries', () async {
    await env.drinks.add(700, DateTime(2026, 12, 29, 10));

    final accepted = await viewModel().updateSettings(
      state().copyWith(intervalMinutes: 120, summaryMinutes: 1320),
    );

    expect(accepted, SaveResult.saved);
    expect(env.settings.settings.intervalMinutes, 120);
    expect(reminderCount(), 8);
    final summary = env.notifications.scheduled[summaryId(env.now)]!;
    expect(summary.at, DateTime(2026, 12, 29, 22));
    expect(summary.body, 'Você bebeu 700 ml de 2 L.');
  });

  test('invalid change keeps old value', () async {
    final accepted = await viewModel().updateSettings(
      state().copyWith(startMinutes: 1380),
    );

    expect(accepted, SaveResult.invalid);
    expect(state(), const ReminderSettings());
    expect(env.settings.settings, const ReminderSettings());
    expect(env.notifications.scheduled, isEmpty);
  });

  test('tells a setting not saved from reminders not updated', () async {
    env.notifications.failing = true;
    final changed = state().copyWith(chosenGoalMl: 3000);

    expect(await viewModel().updateSettings(changed), SaveResult.noticesFailed);
    expect(env.settings.settings.dailyGoalMl, 3000);
    expect(state().dailyGoalMl, 3000);

    env.settings.failing = true;
    expect(
      await viewModel().updateSettings(changed.copyWith(chosenGoalMl: 1000)),
      SaveResult.failed,
    );
    await container.read(settingsViewModelProvider.future);
    expect(state().dailyGoalMl, 3000);
  });

  test('changing default amount reschedules with new button amount', () async {
    await viewModel().updateSettings(state().copyWith(chosenAmountMl: 350));

    expect(env.notifications.scheduled[reminderBaseId]!.drinkAmountMl, 350);
  });

  test('moving the summary to a past time drops the pending one', () async {
    await viewModel().updateSettings(state().copyWith(intervalMinutes: 60));
    expect(env.notifications.scheduled.containsKey(summaryId(env.now)), isTrue);

    await viewModel().updateSettings(state().copyWith(summaryMinutes: 600));

    expect(
      env.notifications.scheduled.containsKey(summaryId(env.now)),
      isFalse,
    );
  });

  test('quick successive changes end with the last one', () async {
    await Future.wait([
      viewModel().updateSettings(state().copyWith(enabled: false)),
      viewModel().updateSettings(state().copyWith(enabled: true)),
      viewModel().updateSettings(state().copyWith(enabled: false)),
    ]);

    expect(env.settings.settings.enabled, isFalse);
    expect(reminderCount(), 0);
  });
}
