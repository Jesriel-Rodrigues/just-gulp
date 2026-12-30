import 'package:just_gulp/data/repositories/drink_repository.dart';
import 'package:just_gulp/data/repositories/preferences_repository.dart';
import 'package:just_gulp/data/repositories/settings_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';

class FakeDrinkRepository implements DrinkRepository {
  final List<DrinkEntry> entries = [];
  int _nextId = 1;

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Future<DrinkEntry> add(int amountMl, DateTime at) async {
    final entry = DrinkEntry(id: _nextId++, amountMl: amountMl, createdAt: at);
    entries.add(entry);
    return entry;
  }

  @override
  Future<void> delete(int id) async =>
      entries.removeWhere((entry) => entry.id == id);

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) async => [
    for (final entry in entries.reversed)
      if (_sameDay(entry.createdAt, day)) entry,
  ];

  @override
  Future<int> totalOn(DateTime day) async =>
      (await entriesOn(day))
          .fold<int>(0, (total, entry) => total + entry.amountMl);
}

class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.settings = const ReminderSettings()]);

  ReminderSettings settings;

  @override
  Future<ReminderSettings> load() async => settings;

  @override
  Future<void> save(ReminderSettings settings) async =>
      this.settings = settings;
}

class FakePreferencesRepository implements PreferencesRepository {
  AppPreferences preferences = const AppPreferences();

  @override
  Future<AppPreferences> load() async => preferences;

  @override
  Future<void> save(AppPreferences preferences) async =>
      this.preferences = preferences;
}
