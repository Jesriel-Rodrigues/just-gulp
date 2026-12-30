import 'package:freezed_annotation/freezed_annotation.dart';

import '../volume.dart';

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

    /// The measure in use when the amounts were last saved.
    @Default(Measure.metric) Measure amountsIn,

    /// Amounts of the buttons on the today screen, from small to large.
    @Default([200, 300, 500]) List<int> quickAmounts,

    /// Whether the first steps were already shown.
    @Default(false) bool welcomeDone,

    /// Whether drinks are also sent to Health Connect.
    @Default(false) bool healthConnect,
  }) = _AppPreferences;
}
