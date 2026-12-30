import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_preferences.dart';

abstract class PreferencesRepository {
  Future<AppPreferences> load();

  Future<void> save(AppPreferences preferences);
}

class PrefsPreferencesRepository implements PreferencesRepository {
  PrefsPreferencesRepository(this._prefs);

  final SharedPreferencesAsync _prefs;

  static const _theme = 'theme';

  @override
  Future<AppPreferences> load() async {
    const defaults = AppPreferences();
    return AppPreferences(
      theme:
          AppTheme.values.asNameMap()[await _prefs.getString(_theme)] ??
          defaults.theme,
    );
  }

  @override
  Future<void> save(AppPreferences preferences) =>
      _prefs.setString(_theme, preferences.theme.name);
}
