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
}
