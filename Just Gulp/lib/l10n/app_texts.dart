import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../domain/goal.dart';
import '../domain/models/reminder_settings.dart';
import '../domain/reminder_schedule.dart';
import '../domain/starter_amounts.dart';
import '../domain/volume.dart';
import 'app_localizations.dart';

/// The texts of the app in one language, with the dates and amounts in them.
///
/// Works without a [BuildContext], as the notices are written in the background.
class AppTexts {
  AppTexts(Locale locale, this.measure)
    : l10n = lookupAppLocalizations(locale) {
    // Only the screens would load the names of days and months by themselves.
    initializeDateFormatting();
  }

  static AppTexts of(BuildContext context) =>
      Localizations.of<AppTexts>(context, AppTexts)!;

  final AppLocalizations l10n;
  final Measure measure;

  late final decimalSeparator = NumberFormat.decimalPattern(l10n.localeName)
      .symbols
      .DECIMAL_SEP;

  String volume(int ml) =>
      formatVolume(ml, measure: measure, decimalSeparator: decimalSeparator);

  /// The buttons on the today screen while the person has not changed them.
  List<int> get starterQuickAmounts => StarterAmounts.of(measure).quickMl;

  /// The goal suggested in the first steps.
  String get suggestedGoal => switch (measure) {
    Measure.metric => l10n.twoLiters,
    Measure.fluidOunces => volume(StarterAmounts.of(measure).goalMl),
  };

  /// Without the dots Portuguese puts in short names, such as 'ter.' and 'dez.'.
  String _date(String pattern, DateTime day) =>
      DateFormat(pattern, l10n.localeName).format(day).replaceAll('.', '');

  String day(DateTime day) => _date(l10n.dayPattern, day);

  String fullDay(DateTime day) => _date(l10n.fullDayPattern, day);

  String month(DateTime day) {
    final name = _date('LLLL', day);
    return l10n.monthOfYear(
      name[0].toUpperCase() + name.substring(1),
      '${day.year}',
    );
  }

  String dayRange(DateTime first, DateTime last) => l10n.dayRange(
    _date(l10n.shortDayPattern, first),
    _date(l10n.shortDayPattern, last),
  );

  /// The first letter of the weekday, as in calendars.
  String weekdayLetter(DateTime day) => _date('EEEEE', day);

  /// The reminders of a day in a sentence, up to the last one that fires, which
  /// may be before the end that was chosen.
  String reminderPlan(ReminderSettings settings) {
    if (!settings.enabled) return l10n.remindersOff;
    final times = reminderTimes(settings);
    return times.length == 1
        ? l10n.oneReminderPerDay(times.single ~/ 60, _hour(times.single))
        : l10n.remindersPerDay(
            times.length,
            times.first ~/ 60,
            _hour(times.first),
            times.last ~/ 60,
            _hour(times.last),
          );
  }

  String _hour(int minutes) => DateFormat(
    minutes % 60 == 0 ? l10n.hourPattern : l10n.hourAndMinutesPattern,
    l10n.localeName,
  ).format(DateTime(2020, 1, 1, minutes ~/ 60, minutes % 60));

  String goalLabel(int totalMl, int goalMl) =>
      goalReached(totalMl, goalMl, measure)
      ? l10n.goalMet
      : l10n.missingForGoal(
          volume(shownMl(goalMl, measure) - shownMl(totalMl, measure)),
        );

  late final reminderPhrases = [
    l10n.phrase1,
    l10n.phrase2,
    l10n.phrase3,
    l10n.phrase4,
    l10n.phrase5,
    l10n.phrase6,
    l10n.phrase7,
    l10n.phrase8,
    l10n.phrase9,
    l10n.phrase10,
    l10n.phrase11,
  ];

  /// A different phrase for each reminder of a day, moving along every day.
  String reminderPhrase(int index, DateTime day) {
    final days =
        DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return reminderPhrases[(index + days) % reminderPhrases.length];
  }
}

class AppTextsDelegate extends LocalizationsDelegate<AppTexts> {
  const AppTextsDelegate(this.measure);

  final Measure measure;

  @override
  bool isSupported(Locale locale) =>
      AppLocalizations.delegate.isSupported(locale);

  @override
  Future<AppTexts> load(Locale locale) =>
      SynchronousFuture(AppTexts(locale, measure));

  @override
  bool shouldReload(AppTextsDelegate old) => old.measure != measure;
}

extension AppTextsContext on BuildContext {
  AppTexts get texts => AppTexts.of(this);
  AppLocalizations get l10n => texts.l10n;
}
