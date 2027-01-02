// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get today => 'Today';

  @override
  String get now => 'Now';

  @override
  String get history => 'History';

  @override
  String get settings => 'Settings';

  @override
  String get help => 'Help';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get confirm => 'Confirm';

  @override
  String get undo => 'Undo';

  @override
  String get add => 'Add';

  @override
  String get allow => 'Allow';

  @override
  String get pause => 'Pause';

  @override
  String get continueButton => 'Continue';

  @override
  String get notNow => 'Not now';

  @override
  String todayAt(String time) {
    return 'Today, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Yesterday, $time';
  }

  @override
  String get dayPattern => 'EEE, MMM d';

  @override
  String get shortDayPattern => 'MMM d';

  @override
  String get fullDayPattern => 'MMM d, y';

  @override
  String monthOfYear(String month, String year) {
    return '$month $year';
  }

  @override
  String dayRange(String first, String last) {
    return '$first – $last';
  }

  @override
  String ofGoal(String goal) {
    return 'of $goal';
  }

  @override
  String missingForGoal(String amount) {
    return '$amount to go';
  }

  @override
  String get goalMet => 'Goal reached!';

  @override
  String get dropletAsleep => 'Sleepy droplet';

  @override
  String get dropletWaking => 'Droplet waking up';

  @override
  String get dropletContent => 'Happy droplet';

  @override
  String get dropletExcited => 'Excited droplet';

  @override
  String get dropletPartying => 'Droplet celebrating';

  @override
  String get goalMetLabel => 'Goal reached';

  @override
  String streak(int days) {
    return '$days days in a row on goal';
  }

  @override
  String get achievements => 'Achievements';

  @override
  String get achievementsNotLoaded => 'Couldn\'t load your achievements';

  @override
  String get see => 'View';

  @override
  String newAchievement(String name) {
    return 'New achievement: $name';
  }

  @override
  String newAchievements(int count) {
    return '$count new achievements';
  }

  @override
  String get locked => 'Locked';

  @override
  String get firstDrink => 'First drink';

  @override
  String get firstGoal => 'First goal reached';

  @override
  String litersDrunk(int liters) {
    return '$liters liters';
  }

  @override
  String litersOf(String drunk, int liters) {
    return '$drunk of $liters L';
  }

  @override
  String daysOf(int done, int total) {
    return '$done of $total days';
  }

  @override
  String get challenges => 'Challenges';

  @override
  String get challengesHint =>
      'One at a time. If you miss a day, the count starts over.';

  @override
  String challengeDone(String name) {
    return 'Challenge complete: $name';
  }

  @override
  String get weekOnGoal => 'A week on goal';

  @override
  String get weekOnGoalHint => 'Reach your goal 7 days in a row.';

  @override
  String get weekWithoutSoda => 'A week without soda';

  @override
  String get weekWithoutSodaHint =>
      'Log what you drink for 7 days in a row, with no soda. Each day counts once it\'s over.';

  @override
  String get earlyMornings => 'Hydrated mornings';

  @override
  String get earlyMorningsHint => 'Have a drink before 10 AM, 5 days in a row.';

  @override
  String get startChallenge => 'Start';

  @override
  String get giveUp => 'Give up';

  @override
  String get askGiveUp => 'Give up the challenge?';

  @override
  String get askSwitchChallenge =>
      'Switch challenges? The days of the current one will be lost.';

  @override
  String get switchChallenge => 'Switch';

  @override
  String timesDone(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Done $times times',
      one: 'Done once',
    );
    return '$_temp0';
  }

  @override
  String get otherAmount => 'Other drink or amount';

  @override
  String get whatYouDrank => 'What did you drink?';

  @override
  String get water => 'Water';

  @override
  String get coffee => 'Coffee';

  @override
  String get tea => 'Tea';

  @override
  String get juice => 'Juice';

  @override
  String get milk => 'Milk';

  @override
  String get soda => 'Soda';

  @override
  String get noDrinksToday => 'Nothing logged today';

  @override
  String get drinksNotLoaded => 'Couldn\'t load your drinks';

  @override
  String get deleteDrink => 'Delete entry';

  @override
  String askLog(String amount) {
    return 'Log $amount?';
  }

  @override
  String logged(String amount) {
    return '$amount logged';
  }

  @override
  String loggedYesterday(String amount, String time) {
    return '$amount logged for yesterday at $time';
  }

  @override
  String deleted(String amount) {
    return '$amount deleted';
  }

  @override
  String get noticesFailed =>
      'Drink logged, but the reminders weren\'t updated.';

  @override
  String get settingNoticesFailed =>
      'Saved, but the reminders weren\'t updated.';

  @override
  String get saveFailed => 'Couldn\'t save. Try again.';

  @override
  String get deleteFailed => 'Couldn\'t delete. Try again.';

  @override
  String get pauseReminders => 'Pause reminders for today';

  @override
  String get resumeReminders => 'Resume reminders';

  @override
  String get askPause => 'Pause reminders until tomorrow?';

  @override
  String get remindersPaused => 'Reminders paused until tomorrow';

  @override
  String get amount => 'Amount';

  @override
  String get inMl => 'In ml';

  @override
  String get inLiters => 'In liters';

  @override
  String get amountOutOfRange => 'Enter 1 ml to 5 L';

  @override
  String get inFluidOunces => 'In fl oz';

  @override
  String get fluidOuncesOutOfRange => 'Enter up to 166 fl oz';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get previousPeriod => 'Previous period';

  @override
  String get nextPeriod => 'Next period';

  @override
  String get historyNotLoaded => 'Couldn\'t load your history';

  @override
  String get noDrinksInPeriod => 'Nothing logged in this period';

  @override
  String get averagePerDay => 'average per logged day';

  @override
  String get daysOnGoal => 'days on goal';

  @override
  String countOf(int count, int total) {
    return '$count of $total';
  }

  @override
  String get tapBar => 'Tap a bar to see that day';

  @override
  String goalLine(String goal) {
    return 'Goal: $goal';
  }

  @override
  String get settingsNotLoaded => 'Couldn\'t load the settings';

  @override
  String get dailyGoal => 'Daily goal';

  @override
  String get defaultAmount => 'Default amount';

  @override
  String get defaultAmountHint => 'Used by the \"Drank\" button in reminders';

  @override
  String get goalAndDrinks => 'Goal and drinks';

  @override
  String get remindersAndSummary => 'Reminders and summary';

  @override
  String get application => 'App';

  @override
  String get reminders => 'Reminders';

  @override
  String remindersPerDay(
    int count,
    int firstHour,
    String first,
    int lastHour,
    String last,
  ) {
    return '$count reminders a day, from $first to $last';
  }

  @override
  String oneReminderPerDay(int hour, String time) {
    return '1 reminder a day, at $time';
  }

  @override
  String get remindersOff => 'Off';

  @override
  String get hourPattern => 'HH:mm';

  @override
  String get hourAndMinutesPattern => 'HH:mm';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get interval => 'Interval';

  @override
  String get remindEvery => 'Remind me every';

  @override
  String get startAfterEnd => 'The start must be before the end';

  @override
  String get summaryBeforeStart => 'The summary must be after the start';

  @override
  String get skipAfterDrink => 'Skip if I just drank';

  @override
  String get skipAfterDrinkHint => 'No reminder right after a drink';

  @override
  String get stopAtGoal => 'Stop at the goal';

  @override
  String get stopAtGoalHint => 'No more reminders that day';

  @override
  String get dailySummary => 'Daily summary';

  @override
  String get quickAmounts => 'Amount buttons';

  @override
  String removeAmount(String amount) {
    return 'Remove $amount';
  }

  @override
  String get look => 'Appearance';

  @override
  String get fromPhone => 'Phone';

  @override
  String get lightLook => 'Light';

  @override
  String get darkLook => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get measures => 'Units';

  @override
  String get automatic => 'Automatic';

  @override
  String get healthHint => 'Sends the water you log from now on';

  @override
  String get healthDenied =>
      'Without the permission, your water isn\'t sent to Health Connect.';

  @override
  String get healthNotInstalled => 'Install Health Connect and try again.';

  @override
  String get healthUnavailable => 'Health Connect doesn\'t work on this phone.';

  @override
  String get notificationsOff => 'Notifications are off';

  @override
  String get notificationsOffHint =>
      'Without them, reminders and the daily summary won\'t show up.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get remindersMayBeLate => 'Reminders may be late';

  @override
  String get remindersMayBeLateHint =>
      'Allow \"Alarms & reminders\" to get them on time.';

  @override
  String get welcomeGoal => 'How much do you want to drink?';

  @override
  String welcomeGoalText(String amount) {
    return 'We suggest $amount a day. If a health professional gave you another number, use theirs.';
  }

  @override
  String get twoLiters => '2 liters';

  @override
  String get welcomeTime => 'When can I remind you?';

  @override
  String get welcomeTimeText =>
      'Reminders arrive between these times, every day.';

  @override
  String get welcomeNotices => 'Can I send notifications?';

  @override
  String get welcomeNoticesText =>
      'That\'s how reminders and the daily summary reach you. You can log water right from a reminder, without opening the app.';

  @override
  String get allowNotices => 'Allow notifications';

  @override
  String get noReminders => 'Not getting reminders?';

  @override
  String get noRemindersText =>
      'Some phones close apps to save battery, and the reminders stop with them. Pick your brand to see how to allow them.';

  @override
  String get menuNamesMayChange =>
      'Names may differ between phone versions. If you can\'t find one, search for it in Settings.';

  @override
  String get xiaomi => 'Xiaomi, Redmi and POCO';

  @override
  String get xiaomiStep1 =>
      'Open Settings, Apps and look for \"Autostart\" (on some models it\'s under Permissions).';

  @override
  String get xiaomiStep2 => 'Turn on Just Gulp in the list.';

  @override
  String get xiaomiStep3 =>
      'Go back to Apps, open Just Gulp and tap \"Battery saver\".';

  @override
  String get xiaomiStep4 => 'Choose \"No restrictions\".';

  @override
  String get huawei => 'Huawei and Honor';

  @override
  String get huaweiStep1 => 'Open Settings, Battery and \"App launch\".';

  @override
  String get huaweiStep2 =>
      'Find Just Gulp and turn off \"Manage automatically\".';

  @override
  String get huaweiStep3 => 'Leave the three options that appear turned on.';

  @override
  String get samsungStep1 => 'Open Settings, \"Device care\" and Battery.';

  @override
  String get samsungStep2 => 'Tap \"Background usage limits\".';

  @override
  String get samsungStep3 => 'Open \"Never sleeping apps\" and add Just Gulp.';

  @override
  String get otherBrands => 'Other brands';

  @override
  String get otherBrandsStep1 => 'Open Settings, Apps and Just Gulp.';

  @override
  String get otherBrandsStep2 =>
      'Tap Battery and choose the unrestricted option.';

  @override
  String drank(String amount) {
    return 'Drank $amount';
  }

  @override
  String get drankWater => 'Drank water';

  @override
  String get snooze => 'Remind me in 5 min';

  @override
  String get reminderTitle => 'Time to drink water';

  @override
  String get snoozedReminder => 'Your 5 minutes are up.';

  @override
  String summaryOf(String day) {
    return 'Summary for $day';
  }

  @override
  String get summaryEmpty => 'Nothing logged that day.';

  @override
  String summaryGoalMet(String total) {
    return 'Goal reached! You drank $total.';
  }

  @override
  String summaryBelowGoal(String total, String goal) {
    return 'You drank $total of $goal.';
  }

  @override
  String get remindersChannel => 'Reminders to drink water';

  @override
  String get summaryChannel => 'Your total at the end of the day';

  @override
  String get phrase1 => 'How about a glass now?';

  @override
  String get phrase2 => 'Quick break for a sip.';

  @override
  String get phrase3 => 'Your glass is waiting.';

  @override
  String get phrase4 => 'Get up, stretch your legs and drink some water.';

  @override
  String get phrase5 => 'One glass now and you\'re closer to your goal.';

  @override
  String get phrase6 => 'It\'s been a while since the last reminder. Shall we?';

  @override
  String get phrase7 => 'Water first, then everything else.';

  @override
  String get phrase8 =>
      'Fill your bottle and have a drink while you\'re at it.';

  @override
  String get phrase9 => 'Just one glass. It\'s quick.';

  @override
  String get phrase10 => 'Keep a glass of water nearby.';

  @override
  String get phrase11 => 'Even a sip helps.';
}
