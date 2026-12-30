import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/preferences_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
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

  test('round-trips every field', () async {
    const preferences = AppPreferences(theme: AppTheme.dark);

    await repository.save(preferences);

    expect(await repository.load(), preferences);
  });
}
