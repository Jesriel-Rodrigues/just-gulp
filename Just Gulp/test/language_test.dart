import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/app.dart';
import 'package:just_gulp/data/repositories/preferences_repository.dart';
import 'package:just_gulp/data/repositories/settings_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:just_gulp/ui/settings/view_models/settings_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../testing/calm_water.dart';
import '../testing/fakes/fake_storage.dart';
import '../testing/test_environment.dart';

void main() {
  late FakeStorage storage;
  late TestEnvironment env;

  late PreferencesRepository preferences;
  Future<void> saveGoal(int ml) => PrefsSettingsRepository(
    SharedPreferencesAsync(),
    Measure.metric,
  ).save(ReminderSettings(chosenGoalMl: ml));

  setUp(() async {
    storage = FakeStorage()..install();
    env = TestEnvironment(storage: storage);
    preferences = PrefsPreferencesRepository(SharedPreferencesAsync());
    await preferences.save(const AppPreferences(welcomeDone: true));
  });

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(JustGulpApp)));
  ReminderSettings settings(WidgetTester tester) =>
      container(tester).read(settingsViewModelProvider).requireValue;

  Future<void> pumpApp(WidgetTester tester) async {
    calmWater(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: env.overrides, child: const JustGulpApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String option) async {
    await tester.scrollUntilVisible(find.text(option), 100);
    await tester.ensureVisible(find.text(option));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option));
    await tester.pumpAndSettle();
  }

  String reminderTitle() => env.notifications.scheduled[reminderBaseId]!.title;

  testWidgets('opens in the language of the phone', (tester) async {
    env.phoneLocales = const [Locale('en', 'US')];
    await pumpApp(tester);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Nothing logged today'), findsOneWidget);
    expect(reminderTitle(), 'Time to drink water');
    expect(env.shortcuts.labels.single, startsWith('Drank '));
  });

  testWidgets('opens in English on a phone in any other language', (
    tester,
  ) async {
    env.phoneLocales = const [Locale('es', 'MX')];
    await pumpApp(tester);

    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('a new choice changes screens, notices and shortcut at once', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(reminderTitle(), 'Hora de beber água');
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();

    await choose(tester, 'English');

    expect(find.text('Settings'), findsOneWidget);
    expect((await preferences.load()).language, LanguageChoice.english);
    expect(reminderTitle(), 'Time to drink water');
    expect(
      env.notifications.scheduled[summaryId(env.now)]!.title,
      'Summary for Tue, Dec 29',
    );
    expect(env.shortcuts.labels.last, startsWith('Drank '));

    await choose(tester, 'Português');
    expect(find.text('Configurações'), findsOneWidget);
    expect(reminderTitle(), 'Hora de beber água');
  });

  testWidgets('tells when the notices stay in the old language', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    env.notifications.failing = true;

    await choose(tester, 'English');

    expect(
      find.text("Saved, but the reminders weren't updated."),
      findsOneWidget,
    );
  });

  testWidgets('follows the phone when its language changes', (tester) async {
    await pumpApp(tester);

    env.phoneLocales = const [Locale('en', 'US')];
    tester.binding.handleLocaleChanged();
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(reminderTitle(), 'Time to drink water');
  });

  testWidgets('keeps the choice when the phone changes', (tester) async {
    await preferences.save(
      const AppPreferences(
        language: LanguageChoice.portuguese,
        welcomeDone: true,
      ),
    );
    env.phoneLocales = const [Locale('en', 'US')];
    await pumpApp(tester);

    expect(find.text('Hoje'), findsOneWidget);
  });

  testWidgets('opening writes the notices only once', (tester) async {
    await pumpApp(tester);

    expect(env.notifications.scheduleCalls, hasLength(15 + 7));
  });

  group('measures', () {
    const english = [Locale('en', 'US')];

    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
    }

    testWidgets('start round in fluid ounces', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);

      expect(find.text('0 fl oz'), findsOneWidget);
      expect(find.text('of 64 fl oz'), findsOneWidget);
      for (final amount in ['8 fl oz', '12 fl oz', '16 fl oz']) {
        expect(find.text(amount), findsOneWidget);
      }
      expect(env.shortcuts.labels.last, 'Drank 8 fl oz');
      expect(env.homeWidget.shown!.goalMl, 1920);
    });

    testWidgets('eight glasses reach the goal exactly', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);

      for (var i = 0; i < 8; i++) {
        env.shortcuts.onDrink!(240);
        await tester.pumpAndSettle();
      }

      expect(find.text('64 fl oz'), findsOneWidget);
      expect(find.text('Goal reached!'), findsOneWidget);
    });

    testWidgets('chosen amounts are kept when switching', (tester) async {
      await saveGoal(2500);
      await preferences.save(
        const AppPreferences(quickAmounts: [200, 250], welcomeDone: true),
      );
      await pumpApp(tester);
      await openSettings(tester);

      await choose(tester, 'fl oz');

      expect(settings(tester).dailyGoalMl, 2500);
      expect(settings(tester).defaultAmountMl, 240);
      expect((await preferences.load()).quickAmounts, [200, 250]);
      await tester.scrollUntilVisible(find.text('8,3 fl oz'), -100);
      expect(find.text('8,3 fl oz'), findsOneWidget);
      expect(env.notifications.scheduled[reminderBaseId]!.drinkAmountMl, 240);
    });

    testWidgets('go back with the language', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await choose(tester, 'English');
      expect(settings(tester).dailyGoalMl, 1920);

      await choose(tester, 'Português');

      expect(settings(tester).dailyGoalMl, 2000);
      expect(settings(tester).defaultAmountMl, 200);
      await tester.scrollUntilVisible(find.byTooltip('Remover 500 ml'), -100);
      expect(find.byTooltip('Remover 500 ml'), findsOneWidget);
    });

    testWidgets('can be ml in English', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);
      await openSettings(tester);

      await choose(tester, 'ml');

      expect(settings(tester).dailyGoalMl, 2000);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('of 2 L'), findsOneWidget);
    });

    testWidgets('a switch that cannot be saved changes nothing', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester);
      storage.failingWrites = true;

      await choose(tester, 'fl oz');

      expect(
        find.text('Não foi possível salvar. Tente de novo.'),
        findsOneWidget,
      );
      expect(settings(tester).dailyGoalMl, 2000);
    });

    testWidgets('typed amounts are in fluid ounces', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);
      await tester.tap(find.text('Other drink or amount'));
      await tester.pumpAndSettle();
      expect(find.text('L'), findsNothing);

      await tester.enterText(find.byType(TextField), '167');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter up to 166 fl oz'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '16.9');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(env.drinks.entries.single.amountMl, 507);
    });

    testWidgets('saving a goal left as it was does not round it', (
      tester,
    ) async {
      env.phoneLocales = english;
      await saveGoal(2500);
      await pumpApp(tester);
      await openSettings(tester);

      await tester.tap(find.text('Daily goal'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '83.3'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(settings(tester).dailyGoalMl, 2500);
    });

    testWidgets('the first steps suggest the goal in fluid ounces', (
      tester,
    ) async {
      env.phoneLocales = english;
      await preferences.save(const AppPreferences());
      await pumpApp(tester);

      expect(find.textContaining('We suggest 64 fl oz a day'), findsOneWidget);
    });

    testWidgets('settings fit a small screen with large text', (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      env.phoneLocales = english;
      await pumpApp(tester);
      await openSettings(tester);

      await tester.scrollUntilVisible(find.text('Automatic'), 100);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('reviewed cases', () {
    Future<void> openSettings(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
    }

    for (final (from, to, goal) in [
      ('Português', 'English', 1920),
      ('English', 'Português', 2000),
    ]) {
      testWidgets('a setting still being saved survives going to $to', (
        tester,
      ) async {
        await pumpApp(tester);
        await openSettings(tester);
        await choose(tester, from);
        final slow = env.notifications.slow = Completer<void>();
        final viewModel = container(tester)
            .read(settingsViewModelProvider.notifier);
        // The first save holds the queue, and the second one waits in it.
        final saves = [
          viewModel.updateSettings(
            settings(tester).copyWith(intervalMinutes: 90),
          ),
          viewModel.updateSettings(
            settings(tester).copyWith(intervalMinutes: 120),
          ),
        ];
        await tester.pump();

        await choose(tester, to);
        slow.complete();
        await Future.wait(saves);
        await tester.pumpAndSettle();

        expect(settings(tester).intervalMinutes, 120);
        expect(settings(tester).dailyGoalMl, goal);
      });
    }

    testWidgets('an added button survives going there and back', (
      tester,
    ) async {
      await preferences.save(
        const AppPreferences(
          quickAmounts: [240, 300, 360, 480],
          welcomeDone: true,
        ),
      );
      await pumpApp(tester);
      await openSettings(tester);

      await choose(tester, 'English');
      await choose(tester, 'Português');

      expect((await preferences.load()).quickAmounts, [240, 300, 360, 480]);
    });

    testWidgets('two choices in a row are both kept', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('fl oz'), 100);
      await tester.pumpAndSettle();

      await tester.tap(find.text('English'));
      await tester.pump();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final saved = await preferences.load();
      expect(saved.language, LanguageChoice.english);
      expect(saved.theme, AppTheme.dark);
    });

    testWidgets('unreadable preferences do not hold the settings', (
      tester,
    ) async {
      storage.failingReads = true;
      await pumpApp(tester);

      expect(find.text('Hoje'), findsOneWidget);
      expect(env.notifications.scheduled, hasLength(15 + 7));
      final result = await container(tester)
          .read(settingsViewModelProvider.notifier)
          .updateSettings(settings(tester).copyWith(chosenGoalMl: 2500));
      expect(result, SaveResult.saved);
    });

    testWidgets('a shortcut that opens the app answers in its language', (
      tester,
    ) async {
      await preferences.save(
        const AppPreferences(
          language: LanguageChoice.english,
          welcomeDone: true,
        ),
      );
      env.shortcuts.opensWith = 240;
      await pumpApp(tester);

      expect(find.text('8 fl oz logged'), findsOneWidget);
    });

    testWidgets('the background is told the language of the notices', (
      tester,
    ) async {
      await pumpApp(tester);
      expect(await preferences.loadShown(), (
        language: 'pt',
        measure: Measure.metric,
      ));
      await openSettings(tester);

      await choose(tester, 'English');

      expect(await preferences.loadShown(), (
        language: 'en',
        measure: Measure.fluidOunces,
      ));
    });

    testWidgets('an amount chosen in ml stays chosen when it is round in '
        'fluid ounces', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      for (final (tile, amount) in [
        ('Quantidade padrão', '240'),
        ('Meta diária', '1920'),
      ]) {
        await tester.scrollUntilVisible(find.text(tile), -100);
        await tester.ensureVisible(find.text(tile));
        await tester.pumpAndSettle();
        await tester.tap(find.text(tile));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), amount);
        await tester.tap(find.text('Salvar'));
        await tester.pumpAndSettle();
      }
      await choose(tester, 'fl oz');

      await container(tester)
          .read(settingsViewModelProvider.notifier)
          .updateSettings(settings(tester).copyWith(intervalMinutes: 90));
      await choose(tester, 'ml');

      expect(settings(tester).defaultAmountMl, 240);
      expect(settings(tester).dailyGoalMl, 1920);
    });

    testWidgets('a dialog left open while the phone changes saves only what '
        'it asked', (tester) async {
      env.phoneLocales = const [Locale('en', 'US')];
      await pumpApp(tester);
      await openSettings(tester);
      await choose(tester, 'Interval');
      await tester.pumpAndSettle();

      env.phoneLocales = const [Locale('pt', 'BR')];
      tester.binding.handleLocaleChanged();
      await tester.pumpAndSettle();
      await tester.tap(find.text('30 min'));
      await tester.pumpAndSettle();

      expect(settings(tester).intervalMinutes, 30);
      expect(settings(tester).dailyGoalMl, 2000);
      expect(settings(tester).defaultAmountMl, 200);
    });

    testWidgets('a button added while the phone changes joins the new ones', (
      tester,
    ) async {
      env.phoneLocales = const [Locale('en', 'US')];
      await pumpApp(tester);
      await openSettings(tester);
      await choose(tester, 'Add');

      env.phoneLocales = const [Locale('pt', 'BR')];
      tester.binding.handleLocaleChanged();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '20');
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();

      expect((await preferences.load()).quickAmounts, [200, 300, 500, 600]);
    });

    testWidgets('preferences that could not be read are read again', (
      tester,
    ) async {
      await preferences.save(
        const AppPreferences(
          language: LanguageChoice.english,
          welcomeDone: true,
        ),
      );
      storage.failingReads = true;
      await pumpApp(tester);
      expect(find.text('Hoje'), findsOneWidget);
      storage.failingReads = false;
      // The background must not take the language of the phone for the chosen.
      expect(await preferences.loadShown(), isNull);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();

      expect(find.text('Today'), findsOneWidget);
      expect(reminderTitle(), 'Time to drink water');
      expect((await preferences.loadShown())?.language, 'en');
    });

    testWidgets('drinking the goal shown on screen reaches it', (tester) async {
      env.phoneLocales = const [Locale('en', 'US')];
      await saveGoal(2500);
      await pumpApp(tester);
      expect(find.text('of 83.3 fl oz'), findsOneWidget);

      // 80 and 3.3 fl oz.
      for (final amount in [2400, 99]) {
        env.shortcuts.onDrink!(amount);
        await tester.pumpAndSettle();
      }

      expect(find.text('83.3 fl oz'), findsOneWidget);
      expect(find.text('Goal reached!'), findsOneWidget);
      expect(
        env.notifications.scheduled[summaryId(env.now)]!.body,
        isNot(contains('of 83.3')),
      );
      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('the average of a single day reads the same as the day', (
      tester,
    ) async {
      env.phoneLocales = const [Locale('en', 'US')];
      await pumpApp(tester);
      env.shortcuts.onDrink!(255);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      // The average and the row of the day.
      expect(find.text('8.5 fl oz'), findsNWidgets(2));
    });

    testWidgets(
      'adding an amount that reads like another one changes nothing',
      (tester) async {
        env.phoneLocales = const [Locale('en', 'US')];
        await preferences.save(
          const AppPreferences(quickAmounts: [200, 250], welcomeDone: true),
        );
        await pumpApp(tester);
        await openSettings(tester);
        await choose(tester, 'Add');
        await tester.enterText(find.byType(TextField), '8.3');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect((await preferences.load()).quickAmounts, [200, 250]);
      },
    );

    testWidgets('a shortcut that opens the app does not outrun the notices', (
      tester,
    ) async {
      env.notifications.needsInit = true;
      env.shortcuts.opensWith = 200;
      final slow = storage.slow = Completer<void>();
      await pumpApp(tester);
      expect(env.drinks.entries, hasLength(1));

      slow.complete();
      await tester.pumpAndSettle();

      expect(find.text('200 ml registrados'), findsOneWidget);
      expect(
        find.text('Registrado, mas os avisos não foram atualizados.'),
        findsNothing,
      );
      expect(
        env.notifications.scheduled[summaryId(env.now)]!.body,
        contains('200 ml'),
      );
    });
  });
}
