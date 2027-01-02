import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @today.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get today;

  /// No description provided for @now.
  ///
  /// In pt, this message translates to:
  /// **'Agora'**
  String get now;

  /// No description provided for @history.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get history;

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @help.
  ///
  /// In pt, this message translates to:
  /// **'Ajuda'**
  String get help;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @confirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @undo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get undo;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @allow.
  ///
  /// In pt, this message translates to:
  /// **'Permitir'**
  String get allow;

  /// No description provided for @pause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @continueButton.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// No description provided for @notNow.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get notNow;

  /// No description provided for @todayAt.
  ///
  /// In pt, this message translates to:
  /// **'Hoje, {time}'**
  String todayAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In pt, this message translates to:
  /// **'Ontem, {time}'**
  String yesterdayAt(String time);

  /// Date pattern of a day, such as 'ter, 29 dez'.
  ///
  /// In pt, this message translates to:
  /// **'EEE, d MMM'**
  String get dayPattern;

  /// Date pattern of the ends of a week, such as '29 dez'.
  ///
  /// In pt, this message translates to:
  /// **'d MMM'**
  String get shortDayPattern;

  /// Date pattern of a day of any year, such as '29 dez 2026'.
  ///
  /// In pt, this message translates to:
  /// **'d MMM y'**
  String get fullDayPattern;

  /// No description provided for @monthOfYear.
  ///
  /// In pt, this message translates to:
  /// **'{month} de {year}'**
  String monthOfYear(String month, String year);

  /// No description provided for @dayRange.
  ///
  /// In pt, this message translates to:
  /// **'{first} – {last}'**
  String dayRange(String first, String last);

  /// No description provided for @ofGoal.
  ///
  /// In pt, this message translates to:
  /// **'de {goal}'**
  String ofGoal(String goal);

  /// No description provided for @missingForGoal.
  ///
  /// In pt, this message translates to:
  /// **'faltam {amount}'**
  String missingForGoal(String amount);

  /// No description provided for @goalMet.
  ///
  /// In pt, this message translates to:
  /// **'Meta batida!'**
  String get goalMet;

  /// Read by screen readers, like the next four.
  ///
  /// In pt, this message translates to:
  /// **'Gota com sono'**
  String get dropletAsleep;

  /// No description provided for @dropletWaking.
  ///
  /// In pt, this message translates to:
  /// **'Gota acordando'**
  String get dropletWaking;

  /// No description provided for @dropletContent.
  ///
  /// In pt, this message translates to:
  /// **'Gota contente'**
  String get dropletContent;

  /// No description provided for @dropletExcited.
  ///
  /// In pt, this message translates to:
  /// **'Gota animada'**
  String get dropletExcited;

  /// No description provided for @dropletPartying.
  ///
  /// In pt, this message translates to:
  /// **'Gota festejando'**
  String get dropletPartying;

  /// Read by screen readers next to a day.
  ///
  /// In pt, this message translates to:
  /// **'Meta batida'**
  String get goalMetLabel;

  /// Only shown from 2 days on.
  ///
  /// In pt, this message translates to:
  /// **'{days} dias seguidos na meta'**
  String streak(int days);

  /// No description provided for @achievements.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get achievements;

  /// No description provided for @achievementsNotLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as conquistas'**
  String get achievementsNotLoaded;

  /// No description provided for @see.
  ///
  /// In pt, this message translates to:
  /// **'Ver'**
  String get see;

  /// No description provided for @newAchievement.
  ///
  /// In pt, this message translates to:
  /// **'Nova conquista: {name}'**
  String newAchievement(String name);

  /// No description provided for @newAchievements.
  ///
  /// In pt, this message translates to:
  /// **'{count} conquistas novas'**
  String newAchievements(int count);

  /// Read by screen readers before an achievement not earned yet.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueada'**
  String get locked;

  /// No description provided for @firstDrink.
  ///
  /// In pt, this message translates to:
  /// **'Primeiro registro'**
  String get firstDrink;

  /// No description provided for @firstGoal.
  ///
  /// In pt, this message translates to:
  /// **'Primeira meta batida'**
  String get firstGoal;

  /// No description provided for @litersDrunk.
  ///
  /// In pt, this message translates to:
  /// **'{liters} litros bebidos'**
  String litersDrunk(int liters);

  /// No description provided for @litersOf.
  ///
  /// In pt, this message translates to:
  /// **'{drunk} de {liters} L'**
  String litersOf(String drunk, int liters);

  /// No description provided for @daysOf.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} dias'**
  String daysOf(int done, int total);

  /// No description provided for @challenges.
  ///
  /// In pt, this message translates to:
  /// **'Desafios'**
  String get challenges;

  /// No description provided for @challengesHint.
  ///
  /// In pt, this message translates to:
  /// **'Um por vez. Se falhar um dia, a contagem recomeça.'**
  String get challengesHint;

  /// No description provided for @challengeDone.
  ///
  /// In pt, this message translates to:
  /// **'Desafio concluído: {name}'**
  String challengeDone(String name);

  /// No description provided for @weekOnGoal.
  ///
  /// In pt, this message translates to:
  /// **'Semana na meta'**
  String get weekOnGoal;

  /// No description provided for @weekOnGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Bata a meta 7 dias seguidos.'**
  String get weekOnGoalHint;

  /// No description provided for @weekWithoutSoda.
  ///
  /// In pt, this message translates to:
  /// **'Semana sem refrigerante'**
  String get weekWithoutSoda;

  /// No description provided for @weekWithoutSodaHint.
  ///
  /// In pt, this message translates to:
  /// **'Registre o que beber por 7 dias seguidos, sem refrigerante. Cada dia conta quando termina.'**
  String get weekWithoutSodaHint;

  /// No description provided for @earlyMornings.
  ///
  /// In pt, this message translates to:
  /// **'Manhã hidratada'**
  String get earlyMornings;

  /// No description provided for @earlyMorningsHint.
  ///
  /// In pt, this message translates to:
  /// **'Beba algo antes das 10h por 5 dias seguidos.'**
  String get earlyMorningsHint;

  /// No description provided for @startChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get startChallenge;

  /// No description provided for @giveUp.
  ///
  /// In pt, this message translates to:
  /// **'Desistir'**
  String get giveUp;

  /// No description provided for @askGiveUp.
  ///
  /// In pt, this message translates to:
  /// **'Desistir do desafio?'**
  String get askGiveUp;

  /// No description provided for @askSwitchChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Trocar de desafio? Os dias do atual serão perdidos.'**
  String get askSwitchChallenge;

  /// No description provided for @switchChallenge.
  ///
  /// In pt, this message translates to:
  /// **'Trocar'**
  String get switchChallenge;

  /// No description provided for @timesDone.
  ///
  /// In pt, this message translates to:
  /// **'{times, plural, one{Concluído 1 vez} other{Concluído {times} vezes}}'**
  String timesDone(int times);

  /// No description provided for @otherAmount.
  ///
  /// In pt, this message translates to:
  /// **'Outra bebida ou quantidade'**
  String get otherAmount;

  /// No description provided for @whatYouDrank.
  ///
  /// In pt, this message translates to:
  /// **'O que você bebeu?'**
  String get whatYouDrank;

  /// No description provided for @water.
  ///
  /// In pt, this message translates to:
  /// **'Água'**
  String get water;

  /// No description provided for @coffee.
  ///
  /// In pt, this message translates to:
  /// **'Café'**
  String get coffee;

  /// No description provided for @tea.
  ///
  /// In pt, this message translates to:
  /// **'Chá'**
  String get tea;

  /// No description provided for @juice.
  ///
  /// In pt, this message translates to:
  /// **'Suco'**
  String get juice;

  /// No description provided for @milk.
  ///
  /// In pt, this message translates to:
  /// **'Leite'**
  String get milk;

  /// No description provided for @soda.
  ///
  /// In pt, this message translates to:
  /// **'Refrigerante'**
  String get soda;

  /// No description provided for @noDrinksToday.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro hoje'**
  String get noDrinksToday;

  /// No description provided for @drinksNotLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os registros'**
  String get drinksNotLoaded;

  /// No description provided for @deleteDrink.
  ///
  /// In pt, this message translates to:
  /// **'Apagar registro'**
  String get deleteDrink;

  /// No description provided for @askLog.
  ///
  /// In pt, this message translates to:
  /// **'Registrar {amount}?'**
  String askLog(String amount);

  /// No description provided for @logged.
  ///
  /// In pt, this message translates to:
  /// **'{amount} registrados'**
  String logged(String amount);

  /// No description provided for @loggedYesterday.
  ///
  /// In pt, this message translates to:
  /// **'{amount} registrados ontem, às {time}'**
  String loggedYesterday(String amount, String time);

  /// No description provided for @deleted.
  ///
  /// In pt, this message translates to:
  /// **'{amount} apagados'**
  String deleted(String amount);

  /// No description provided for @noticesFailed.
  ///
  /// In pt, this message translates to:
  /// **'Registrado, mas os avisos não foram atualizados.'**
  String get noticesFailed;

  /// No description provided for @settingNoticesFailed.
  ///
  /// In pt, this message translates to:
  /// **'Salvo, mas os avisos não foram atualizados.'**
  String get settingNoticesFailed;

  /// No description provided for @saveFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível salvar. Tente de novo.'**
  String get saveFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível apagar. Tente de novo.'**
  String get deleteFailed;

  /// No description provided for @pauseReminders.
  ///
  /// In pt, this message translates to:
  /// **'Pausar lembretes por hoje'**
  String get pauseReminders;

  /// No description provided for @resumeReminders.
  ///
  /// In pt, this message translates to:
  /// **'Retomar lembretes'**
  String get resumeReminders;

  /// No description provided for @askPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar os lembretes até amanhã?'**
  String get askPause;

  /// No description provided for @remindersPaused.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes pausados até amanhã'**
  String get remindersPaused;

  /// No description provided for @amount.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade'**
  String get amount;

  /// No description provided for @inMl.
  ///
  /// In pt, this message translates to:
  /// **'Em ml'**
  String get inMl;

  /// No description provided for @inLiters.
  ///
  /// In pt, this message translates to:
  /// **'Em litros'**
  String get inLiters;

  /// No description provided for @amountOutOfRange.
  ///
  /// In pt, this message translates to:
  /// **'Informe de 1 ml a 5 L'**
  String get amountOutOfRange;

  /// No description provided for @inFluidOunces.
  ///
  /// In pt, this message translates to:
  /// **'Em fl oz'**
  String get inFluidOunces;

  /// No description provided for @fluidOuncesOutOfRange.
  ///
  /// In pt, this message translates to:
  /// **'Informe até 166 fl oz'**
  String get fluidOuncesOutOfRange;

  /// No description provided for @week.
  ///
  /// In pt, this message translates to:
  /// **'Semana'**
  String get week;

  /// No description provided for @month.
  ///
  /// In pt, this message translates to:
  /// **'Mês'**
  String get month;

  /// No description provided for @previousPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Período anterior'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Próximo período'**
  String get nextPeriod;

  /// No description provided for @historyNotLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar o histórico'**
  String get historyNotLoaded;

  /// No description provided for @noDrinksInPeriod.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro neste período'**
  String get noDrinksInPeriod;

  /// No description provided for @averagePerDay.
  ///
  /// In pt, this message translates to:
  /// **'média por dia com registro'**
  String get averagePerDay;

  /// No description provided for @daysOnGoal.
  ///
  /// In pt, this message translates to:
  /// **'dias com a meta batida'**
  String get daysOnGoal;

  /// No description provided for @countOf.
  ///
  /// In pt, this message translates to:
  /// **'{count} de {total}'**
  String countOf(int count, int total);

  /// No description provided for @tapBar.
  ///
  /// In pt, this message translates to:
  /// **'Toque em uma barra para ver o dia'**
  String get tapBar;

  /// No description provided for @goalLine.
  ///
  /// In pt, this message translates to:
  /// **'Meta: {goal}'**
  String goalLine(String goal);

  /// No description provided for @settingsNotLoaded.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as configurações'**
  String get settingsNotLoaded;

  /// No description provided for @dailyGoal.
  ///
  /// In pt, this message translates to:
  /// **'Meta diária'**
  String get dailyGoal;

  /// No description provided for @defaultAmount.
  ///
  /// In pt, this message translates to:
  /// **'Quantidade padrão'**
  String get defaultAmount;

  /// No description provided for @defaultAmountHint.
  ///
  /// In pt, this message translates to:
  /// **'Usada no botão \"Bebi\" da notificação'**
  String get defaultAmountHint;

  /// No description provided for @goalAndDrinks.
  ///
  /// In pt, this message translates to:
  /// **'Meta e bebidas'**
  String get goalAndDrinks;

  /// No description provided for @remindersAndSummary.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes e resumo'**
  String get remindersAndSummary;

  /// No description provided for @application.
  ///
  /// In pt, this message translates to:
  /// **'Aplicativo'**
  String get application;

  /// No description provided for @reminders.
  ///
  /// In pt, this message translates to:
  /// **'Lembretes'**
  String get reminders;

  /// No description provided for @remindersPerDay.
  ///
  /// In pt, this message translates to:
  /// **'{count} lembretes por dia, {firstHour, plural, =0{da} =1{da} other{das}} {first} {lastHour, plural, =0{à} =1{à} other{às}} {last}'**
  String remindersPerDay(
    int count,
    int firstHour,
    String first,
    int lastHour,
    String last,
  );

  /// No description provided for @oneReminderPerDay.
  ///
  /// In pt, this message translates to:
  /// **'1 lembrete por dia, {hour, plural, =0{à} =1{à} other{às}} {time}'**
  String oneReminderPerDay(int hour, String time);

  /// No description provided for @remindersOff.
  ///
  /// In pt, this message translates to:
  /// **'Desligados'**
  String get remindersOff;

  /// Time pattern of a whole hour in a sentence, such as '8h'.
  ///
  /// In pt, this message translates to:
  /// **'H\'h\''**
  String get hourPattern;

  /// No description provided for @hourAndMinutesPattern.
  ///
  /// In pt, this message translates to:
  /// **'H\'h\'mm'**
  String get hourAndMinutesPattern;

  /// No description provided for @start.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get start;

  /// No description provided for @end.
  ///
  /// In pt, this message translates to:
  /// **'Fim'**
  String get end;

  /// No description provided for @interval.
  ///
  /// In pt, this message translates to:
  /// **'Intervalo'**
  String get interval;

  /// No description provided for @remindEvery.
  ///
  /// In pt, this message translates to:
  /// **'Avisar a cada'**
  String get remindEvery;

  /// No description provided for @startAfterEnd.
  ///
  /// In pt, this message translates to:
  /// **'O início precisa ser antes do fim'**
  String get startAfterEnd;

  /// No description provided for @summaryBeforeStart.
  ///
  /// In pt, this message translates to:
  /// **'O resumo precisa ser depois do início'**
  String get summaryBeforeStart;

  /// No description provided for @skipAfterDrink.
  ///
  /// In pt, this message translates to:
  /// **'Pular se acabou de beber'**
  String get skipAfterDrink;

  /// No description provided for @skipAfterDrinkHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem lembrete logo depois de um registro'**
  String get skipAfterDrinkHint;

  /// No description provided for @stopAtGoal.
  ///
  /// In pt, this message translates to:
  /// **'Parar ao bater a meta'**
  String get stopAtGoal;

  /// No description provided for @stopAtGoalHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem mais lembretes naquele dia'**
  String get stopAtGoalHint;

  /// No description provided for @dailySummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo do dia'**
  String get dailySummary;

  /// No description provided for @quickAmounts.
  ///
  /// In pt, this message translates to:
  /// **'Botões de quantidade'**
  String get quickAmounts;

  /// No description provided for @removeAmount.
  ///
  /// In pt, this message translates to:
  /// **'Remover {amount}'**
  String removeAmount(String amount);

  /// No description provided for @look.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get look;

  /// No description provided for @fromPhone.
  ///
  /// In pt, this message translates to:
  /// **'Celular'**
  String get fromPhone;

  /// No description provided for @lightLook.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get lightLook;

  /// No description provided for @darkLook.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get darkLook;

  /// No description provided for @language.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @measures.
  ///
  /// In pt, this message translates to:
  /// **'Medidas'**
  String get measures;

  /// No description provided for @automatic.
  ///
  /// In pt, this message translates to:
  /// **'Automática'**
  String get automatic;

  /// No description provided for @healthHint.
  ///
  /// In pt, this message translates to:
  /// **'Envia a água que você registrar a partir de agora'**
  String get healthHint;

  /// No description provided for @healthDenied.
  ///
  /// In pt, this message translates to:
  /// **'Sem a permissão, a água não vai para o Health Connect.'**
  String get healthDenied;

  /// No description provided for @healthNotInstalled.
  ///
  /// In pt, this message translates to:
  /// **'Instale o Health Connect e tente de novo.'**
  String get healthNotInstalled;

  /// No description provided for @healthUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'O Health Connect não funciona neste celular.'**
  String get healthUnavailable;

  /// No description provided for @notificationsOff.
  ///
  /// In pt, this message translates to:
  /// **'As notificações estão desligadas'**
  String get notificationsOff;

  /// No description provided for @notificationsOffHint.
  ///
  /// In pt, this message translates to:
  /// **'Sem elas, os lembretes e o resumo do dia não aparecem.'**
  String get notificationsOffHint;

  /// No description provided for @openSettings.
  ///
  /// In pt, this message translates to:
  /// **'Abrir configurações'**
  String get openSettings;

  /// No description provided for @remindersMayBeLate.
  ///
  /// In pt, this message translates to:
  /// **'Os lembretes podem atrasar'**
  String get remindersMayBeLate;

  /// No description provided for @remindersMayBeLateHint.
  ///
  /// In pt, this message translates to:
  /// **'Permita \"Alarmes e lembretes\" para receber na hora certa.'**
  String get remindersMayBeLateHint;

  /// No description provided for @welcomeGoal.
  ///
  /// In pt, this message translates to:
  /// **'Quanto você quer beber?'**
  String get welcomeGoal;

  /// No description provided for @welcomeGoalText.
  ///
  /// In pt, this message translates to:
  /// **'Sugerimos {amount} por dia. Se um profissional de saúde indicou outro valor, use o dele.'**
  String welcomeGoalText(String amount);

  /// No description provided for @twoLiters.
  ///
  /// In pt, this message translates to:
  /// **'2 litros'**
  String get twoLiters;

  /// No description provided for @welcomeTime.
  ///
  /// In pt, this message translates to:
  /// **'Quando posso avisar?'**
  String get welcomeTime;

  /// No description provided for @welcomeTimeText.
  ///
  /// In pt, this message translates to:
  /// **'Os lembretes chegam dentro desse horário, todos os dias.'**
  String get welcomeTimeText;

  /// No description provided for @welcomeNotices.
  ///
  /// In pt, this message translates to:
  /// **'Posso mandar avisos?'**
  String get welcomeNotices;

  /// No description provided for @welcomeNoticesText.
  ///
  /// In pt, this message translates to:
  /// **'É assim que os lembretes e o resumo do dia chegam até você. Dá para registrar a água direto no aviso, sem abrir o app.'**
  String get welcomeNoticesText;

  /// No description provided for @allowNotices.
  ///
  /// In pt, this message translates to:
  /// **'Permitir avisos'**
  String get allowNotices;

  /// No description provided for @noReminders.
  ///
  /// In pt, this message translates to:
  /// **'Os lembretes não chegam?'**
  String get noReminders;

  /// No description provided for @noRemindersText.
  ///
  /// In pt, this message translates to:
  /// **'Alguns celulares fecham apps para economizar bateria e os avisos param junto. Escolha a marca do seu para ver como liberar.'**
  String get noRemindersText;

  /// No description provided for @menuNamesMayChange.
  ///
  /// In pt, this message translates to:
  /// **'Os nomes podem mudar conforme a versão do celular. Se não achar, use a busca das Configurações.'**
  String get menuNamesMayChange;

  /// No description provided for @xiaomi.
  ///
  /// In pt, this message translates to:
  /// **'Xiaomi, Redmi e POCO'**
  String get xiaomi;

  /// No description provided for @xiaomiStep1.
  ///
  /// In pt, this message translates to:
  /// **'Abra Configurações, Apps e procure \"Início automático\" (em alguns modelos fica em Permissões).'**
  String get xiaomiStep1;

  /// No description provided for @xiaomiStep2.
  ///
  /// In pt, this message translates to:
  /// **'Ative o Just Gulp na lista.'**
  String get xiaomiStep2;

  /// No description provided for @xiaomiStep3.
  ///
  /// In pt, this message translates to:
  /// **'Volte em Apps, abra o Just Gulp e toque em \"Economia de bateria\".'**
  String get xiaomiStep3;

  /// No description provided for @xiaomiStep4.
  ///
  /// In pt, this message translates to:
  /// **'Escolha \"Sem restrições\".'**
  String get xiaomiStep4;

  /// No description provided for @huawei.
  ///
  /// In pt, this message translates to:
  /// **'Huawei e Honor'**
  String get huawei;

  /// No description provided for @huaweiStep1.
  ///
  /// In pt, this message translates to:
  /// **'Abra Configurações, Bateria e \"Inicialização de aplicativos\".'**
  String get huaweiStep1;

  /// No description provided for @huaweiStep2.
  ///
  /// In pt, this message translates to:
  /// **'Encontre o Just Gulp e desligue \"Gerenciar automaticamente\".'**
  String get huaweiStep2;

  /// No description provided for @huaweiStep3.
  ///
  /// In pt, this message translates to:
  /// **'Deixe ligadas as três opções que aparecem.'**
  String get huaweiStep3;

  /// No description provided for @samsungStep1.
  ///
  /// In pt, this message translates to:
  /// **'Abra Configurações, \"Assistência do aparelho\" e Bateria.'**
  String get samsungStep1;

  /// No description provided for @samsungStep2.
  ///
  /// In pt, this message translates to:
  /// **'Toque em \"Limites de uso em segundo plano\".'**
  String get samsungStep2;

  /// No description provided for @samsungStep3.
  ///
  /// In pt, this message translates to:
  /// **'Abra \"Aplicativos nunca suspensos\" e adicione o Just Gulp.'**
  String get samsungStep3;

  /// No description provided for @otherBrands.
  ///
  /// In pt, this message translates to:
  /// **'Outras marcas'**
  String get otherBrands;

  /// No description provided for @otherBrandsStep1.
  ///
  /// In pt, this message translates to:
  /// **'Abra Configurações, Apps e Just Gulp.'**
  String get otherBrandsStep1;

  /// No description provided for @otherBrandsStep2.
  ///
  /// In pt, this message translates to:
  /// **'Toque em Bateria e escolha a opção sem restrições.'**
  String get otherBrandsStep2;

  /// Button of a reminder and shortcut of the app icon.
  ///
  /// In pt, this message translates to:
  /// **'Bebi {amount}'**
  String drank(String amount);

  /// No description provided for @drankWater.
  ///
  /// In pt, this message translates to:
  /// **'Bebi água'**
  String get drankWater;

  /// No description provided for @snooze.
  ///
  /// In pt, this message translates to:
  /// **'Lembrar em 5 min'**
  String get snooze;

  /// No description provided for @reminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Hora de beber água'**
  String get reminderTitle;

  /// No description provided for @snoozedReminder.
  ///
  /// In pt, this message translates to:
  /// **'Já se passaram 5 minutos.'**
  String get snoozedReminder;

  /// No description provided for @summaryOf.
  ///
  /// In pt, this message translates to:
  /// **'Resumo de {day}'**
  String summaryOf(String day);

  /// No description provided for @summaryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum registro no dia.'**
  String get summaryEmpty;

  /// No description provided for @summaryGoalMet.
  ///
  /// In pt, this message translates to:
  /// **'Meta batida! Você bebeu {total}.'**
  String summaryGoalMet(String total);

  /// No description provided for @summaryBelowGoal.
  ///
  /// In pt, this message translates to:
  /// **'Você bebeu {total} de {goal}.'**
  String summaryBelowGoal(String total, String goal);

  /// No description provided for @remindersChannel.
  ///
  /// In pt, this message translates to:
  /// **'Avisos para beber água'**
  String get remindersChannel;

  /// No description provided for @summaryChannel.
  ///
  /// In pt, this message translates to:
  /// **'Total bebido, no fim do dia'**
  String get summaryChannel;

  /// No description provided for @phrase1.
  ///
  /// In pt, this message translates to:
  /// **'Que tal um copo agora?'**
  String get phrase1;

  /// No description provided for @phrase2.
  ///
  /// In pt, this message translates to:
  /// **'Uma pausa rápida para um gole.'**
  String get phrase2;

  /// No description provided for @phrase3.
  ///
  /// In pt, this message translates to:
  /// **'Seu copo está esperando.'**
  String get phrase3;

  /// No description provided for @phrase4.
  ///
  /// In pt, this message translates to:
  /// **'Levante, estique as pernas e beba água.'**
  String get phrase4;

  /// No description provided for @phrase5.
  ///
  /// In pt, this message translates to:
  /// **'Um copo agora e a meta fica mais perto.'**
  String get phrase5;

  /// No description provided for @phrase6.
  ///
  /// In pt, this message translates to:
  /// **'Faz um tempinho desde o último aviso. Bora?'**
  String get phrase6;

  /// No description provided for @phrase7.
  ///
  /// In pt, this message translates to:
  /// **'Água primeiro, depois o resto.'**
  String get phrase7;

  /// No description provided for @phrase8.
  ///
  /// In pt, this message translates to:
  /// **'Encha a garrafa e aproveite para beber.'**
  String get phrase8;

  /// No description provided for @phrase9.
  ///
  /// In pt, this message translates to:
  /// **'Só um copo. É rapidinho.'**
  String get phrase9;

  /// No description provided for @phrase10.
  ///
  /// In pt, this message translates to:
  /// **'Deixe um copo de água por perto.'**
  String get phrase10;

  /// No description provided for @phrase11.
  ///
  /// In pt, this message translates to:
  /// **'Um gole agora já ajuda.'**
  String get phrase11;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
