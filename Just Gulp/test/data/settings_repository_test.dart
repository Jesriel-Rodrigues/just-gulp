import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/settings_repository.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late SettingsRepository repository;
  SettingsRepository repositoryIn(Measure measure) =>
      PrefsSettingsRepository(SharedPreferencesAsync(), measure);

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    repository = repositoryIn(Measure.metric);
  });

  test('returns defaults when empty', () async {
    expect(await repository.load(), const ReminderSettings());
  });

  test('round-trips every field', () async {
    final settings = ReminderSettings(
      pausedUntil: DateTime(2026, 12, 30),
      enabled: false,
      startMinutes: 420,
      endMinutes: 1200,
      intervalMinutes: 90,
      chosenAmountMl: 350,
      summaryMinutes: 1230,
      chosenGoalMl: 2500,
      stopAtGoal: false,
      skipAfterDrink: false,
    );

    await repository.save(settings);

    expect(await repository.load(), settings);
  });

  test('a pause can be removed', () async {
    await repository.save(
      ReminderSettings(pausedUntil: DateTime(2026, 12, 30)),
    );
    await repository.save(const ReminderSettings());

    expect((await repository.load()).pausedUntil, isNull);
  });

  test('rejects invalid settings', () async {
    await expectLater(
      repository.save(const ReminderSettings(intervalMinutes: 45)),
      throwsArgumentError,
    );
    expect(await repository.load(), const ReminderSettings());
  });

  test('falls back to defaults when stored values are invalid', () async {
    await SharedPreferencesAsync().setInt('intervalMinutes', 0);

    expect(await repository.load(), const ReminderSettings());
  });

  group('starting amounts', () {
    Future<(int, int)> amountsIn(Measure measure) async {
      final settings = await repositoryIn(measure).load();
      return (settings.dailyGoalMl, settings.defaultAmountMl);
    }

    test('follow the measure, also after saving something else', () async {
      expect(await amountsIn(Measure.fluidOunces), (1920, 240));

      for (final measure in Measure.values) {
        final repository = repositoryIn(measure);
        await repository.save(
          (await repository.load()).copyWith(intervalMinutes: 90),
        );
        expect(await amountsIn(Measure.metric), (2000, 200));
        expect(await amountsIn(Measure.fluidOunces), (1920, 240));
      }
    });

    test('stored by earlier versions follow it too', () async {
      await SharedPreferencesAsync().setInt('dailyGoalMl', 2000);
      await SharedPreferencesAsync().setInt('defaultAmountMl', 200);

      expect(await amountsIn(Measure.fluidOunces), (1920, 240));
    });

    test('are replaced by chosen ones in any measure', () async {
      await repository.save(
        const ReminderSettings(chosenGoalMl: 2500, chosenAmountMl: 250),
      );

      expect(await amountsIn(Measure.metric), (2500, 250));
      expect(await amountsIn(Measure.fluidOunces), (2500, 250));
    });
  });
}
