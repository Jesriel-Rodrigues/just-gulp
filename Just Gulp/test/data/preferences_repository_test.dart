import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/preferences_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  late PreferencesRepository repository;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    repository = PrefsPreferencesRepository(SharedPreferencesAsync());
  });

  test('returns defaults when empty or unknown', () async {
    expect(await repository.load(), const AppPreferences());

    await SharedPreferencesAsync().setString('theme', 'purple');
    expect(await repository.load(), const AppPreferences());
  });

  test('ignores stored amounts that make no sense', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setStringList('quickAmounts', ['0', 'x', '250']);
    expect((await repository.load()).quickAmounts, [250]);

    await prefs.setStringList('quickAmounts', ['x']);
    expect((await repository.load()).quickAmounts, isNull);
  });

  test('round-trips every field', () async {
    const preferences = AppPreferences(
      theme: AppTheme.dark,
      language: LanguageChoice.english,
      measure: MeasureChoice.metric,
      quickAmounts: [150, 750],
      welcomeDone: true,
      healthConnect: true,
    );

    await repository.save(preferences);

    expect(await repository.load(), preferences);
  });

  test(
    'starting amounts stored by earlier versions count as unchanged',
    () async {
      await SharedPreferencesAsync().setStringList('quickAmounts', [
        '200',
        '300',
        '500',
      ]);

      expect((await repository.load()).quickAmounts, isNull);
    },
  );

  test('changed amounts can go back to the starting ones', () async {
    await repository.save(const AppPreferences(quickAmounts: [250]));
    await repository.save(const AppPreferences());

    expect((await repository.load()).quickAmounts, isNull);
  });

  test('remembers what the notices were written in', () async {
    expect(await repository.loadShown(), isNull);

    const shown = (language: 'en', measure: Measure.fluidOunces);
    await repository.saveShown(shown);

    expect(await repository.loadShown(), shown);
  });

  test(
    'amounts chosen now are kept even when they are starting ones',
    () async {
      const chosen = AppPreferences(quickAmounts: [200, 300, 500]);
      await repository.save(chosen);

      expect(await repository.load(), chosen);
    },
  );
}
