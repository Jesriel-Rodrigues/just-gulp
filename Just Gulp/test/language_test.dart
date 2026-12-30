import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/app.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/calm_water.dart';
import '../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  setUp(() => env = TestEnvironment());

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
    expect(env.preferences.preferences.language, LanguageChoice.english);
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
    env.preferences.preferences = env.preferences.preferences.copyWith(
      language: LanguageChoice.portuguese,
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
      env.settings.settings = env.settings.settings.copyWith(dailyGoalMl: 2500);
      env.preferences.preferences = env.preferences.preferences.copyWith(
        quickAmounts: [200, 250],
      );
      await pumpApp(tester);
      await openSettings(tester);

      await choose(tester, 'fl oz');

      expect(env.settings.settings.dailyGoalMl, 2500);
      expect(env.settings.settings.defaultAmountMl, 240);
      expect(env.preferences.preferences.quickAmounts, [240, 250]);
      expect(find.text('8,3 fl oz'), findsOneWidget);
      expect(env.notifications.scheduled[reminderBaseId]!.drinkAmountMl, 240);
    });

    testWidgets('go back with the language', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await choose(tester, 'English');
      expect(env.settings.settings.dailyGoalMl, 1920);

      await choose(tester, 'Português');

      expect(env.settings.settings.dailyGoalMl, 2000);
      expect(env.settings.settings.defaultAmountMl, 200);
      expect(env.preferences.preferences.quickAmounts, [200, 300, 500]);
    });

    testWidgets('can be ml in English', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);
      await openSettings(tester);

      await choose(tester, 'ml');

      expect(env.settings.settings.dailyGoalMl, 2000);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('of 2 L'), findsOneWidget);
    });

    testWidgets('a switch that cannot be saved changes nothing', (
      tester,
    ) async {
      await pumpApp(tester);
      await openSettings(tester);
      env.preferences.failing = true;

      await choose(tester, 'fl oz');

      expect(
        find.text('Não foi possível salvar. Tente de novo.'),
        findsOneWidget,
      );
      expect(env.settings.settings.dailyGoalMl, 2000);
    });

    testWidgets('typed amounts are in fluid ounces', (tester) async {
      env.phoneLocales = english;
      await pumpApp(tester);
      await tester.tap(find.text('Other amount'));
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
      env.settings.settings = env.settings.settings.copyWith(dailyGoalMl: 2500);
      await pumpApp(tester);
      await openSettings(tester);

      await tester.tap(find.text('Daily goal'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '83.3'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(env.settings.settings.dailyGoalMl, 2500);
    });

    testWidgets('the first steps suggest the goal in fluid ounces', (
      tester,
    ) async {
      env.phoneLocales = english;
      env.preferences.preferences = const AppPreferences();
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
}
