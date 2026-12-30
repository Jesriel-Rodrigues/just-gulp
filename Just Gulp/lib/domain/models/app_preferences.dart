import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_preferences.freezed.dart';

const maxQuickAmounts = 6;

enum AppTheme { system, light, dark }

enum LanguageChoice { system, portuguese, english }

/// [automatic] follows the language: fluid ounces in English, ml in Portuguese.
enum MeasureChoice { automatic, metric, fluidOunces }

/// Choices about the app itself, which do not affect the reminders.
@freezed
abstract class AppPreferences with _$AppPreferences {
  const factory AppPreferences({
    @Default(AppTheme.system) AppTheme theme,
    @Default(LanguageChoice.system) LanguageChoice language,
    @Default(MeasureChoice.automatic) MeasureChoice measure,

    /// Amounts of the buttons on the today screen, from small to large. Null
    /// until the person changes them, for the ones the app starts with.
    List<int>? quickAmounts,

    /// Whether the first steps were already shown.
    @Default(false) bool welcomeDone,

    /// Whether drinks are also sent to Health Connect.
    @Default(false) bool healthConnect,
  }) = _AppPreferences;
}
