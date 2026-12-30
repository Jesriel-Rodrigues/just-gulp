import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_preferences.freezed.dart';

enum AppTheme { system, light, dark }

/// Choices about the app itself, which do not affect the reminders.
@freezed
abstract class AppPreferences with _$AppPreferences {
  const factory AppPreferences({@Default(AppTheme.system) AppTheme theme}) =
      _AppPreferences;
}
