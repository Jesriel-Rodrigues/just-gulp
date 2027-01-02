import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:just_gulp/ui/today/widgets/tide_background.dart';
import 'package:just_gulp/ui/today/widgets/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/calm_water.dart';
import '../../../testing/localized_app.dart';
import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  setUp(() => env = TestEnvironment());

  Future<void> pumpScreen(WidgetTester tester) async {
    calmWater(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: env.overrides,
        child: LocalizedApp(
          theme: buildTheme(Brightness.light),
          home: const TodayScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder total(String text) => find.descendant(
    of: find.byKey(const Key('today-total')),
    matching: find.text(text),
  );

  Future<void> submitOther(
    WidgetTester tester,
    String text, {
    bool liters = false,
  }) async {
    await tester.tap(find.text('Outra bebida ou quantidade'));
    await tester.pumpAndSettle();
    if (liters) {
      await tester.tap(find.text('L'));
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byType(TextField), text);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows an empty day', (tester) async {
    await pumpScreen(tester);

    expect(total('0 ml'), findsOneWidget);
    expect(find.text('Nenhum registro hoje'), findsOneWidget);
  });

  testWidgets('screen readers get the droplet apart from the total', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Gota com sono')),
      isSemantics(label: 'Gota com sono', isImage: true),
    );
    expect(
      tester.getSemantics(total('0 ml')),
      isNot(isSemantics(isImage: true)),
    );
  });

  testWidgets('shows how much is missing for the goal', (tester) async {
    await env.drinks.add(900, env.now);
    await pumpScreen(tester);

    expect(total('de 2 L'), findsOneWidget);
    expect(total('faltam 1,1 L'), findsOneWidget);
  });

  testWidgets('shows the streak even if the goals cannot be saved', (
    tester,
  ) async {
    env.achievements.failingGoals = true;
    for (var i = 1; i < 4; i++) {
      await env.drinks.add(2000, env.now.subtract(Duration(days: i)));
    }
    await pumpScreen(tester);

    expect(find.text('3 dias seguidos na meta'), findsOneWidget);
  });

  testWidgets('shows the streak from two days on', (tester) async {
    await env.drinks.add(2000, env.now.subtract(const Duration(days: 1)));
    await pumpScreen(tester);
    expect(find.textContaining('dias seguidos'), findsNothing);

    await submitOther(tester, '2', liters: true);
    expect(find.text('2 dias seguidos na meta'), findsOneWidget);
  });

  testWidgets('uses the chosen quick amounts', (tester) async {
    env.preferences.preferences = const AppPreferences(
      welcomeDone: true,
      quickAmounts: [150],
    );
    await pumpScreen(tester);

    expect(find.widgetWithText(FilledButton, '150 ml'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '200 ml'), findsNothing);
  });

  Future<void> submitAt(
    WidgetTester tester,
    int hour,
    int minute, {
    Duration takes = Duration.zero,
  }) async {
    await tester.tap(find.text('Outra bebida ou quantidade'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '300');
    await tester.tap(find.text('Agora'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, '$hour');
    await tester.enterText(fields.last, '$minute');
    env.now = env.now.add(takes);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  testWidgets('another drink counts for the goal and shows its name', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Outra bebida ou quantidade'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Café'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '200');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(env.drinks.entries.single.kind, DrinkKind.coffee);
    expect(total('200 ml'), findsOneWidget);
    expect(find.text('Café, 15:30'), findsOneWidget);
  });

  testWidgets('a drink can be logged at an earlier time', (tester) async {
    await pumpScreen(tester);

    await submitAt(tester, 12, 15);
    expect(find.text('Hoje, 12:15'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(env.drinks.entries.single.createdAt, DateTime(2026, 12, 29, 12, 15));
    expect(find.text('12:15'), findsOneWidget);
    expect(total('300 ml'), findsOneWidget);
  });

  testWidgets('the current time is today, however long the dialog was open', (
    tester,
  ) async {
    await pumpScreen(tester);

    await submitAt(tester, 15, 31, takes: const Duration(minutes: 1));
    expect(find.text('Hoje, 15:31'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(env.drinks.entries.single.createdAt, DateTime(2026, 12, 29, 15, 31));
    expect(total('300 ml'), findsOneWidget);
  });

  testWidgets('pausing says when only the reminders failed', (tester) async {
    await pumpScreen(tester);
    env.notifications.failing = true;

    await tester.tap(find.byTooltip('Pausar lembretes por hoje'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();

    expect(find.text(ptTexts.l10n.settingNoticesFailed), findsOneWidget);
    expect(find.text(ptTexts.l10n.saveFailed), findsNothing);
  });

  testWidgets('a time still to come means yesterday, and says so', (
    tester,
  ) async {
    await pumpScreen(tester);

    await submitAt(tester, 23, 10);
    expect(find.text('Ontem, 23:10'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(env.drinks.entries.single.createdAt, DateTime(2026, 12, 28, 23, 10));
    expect(total('0 ml'), findsOneWidget);
    expect(find.text('300 ml registrados ontem, às 23:10'), findsOneWidget);
  });

  testWidgets('reminders can be paused for today and resumed', (tester) async {
    bool hasMoreToday() => env.notifications.scheduled.values.any(
      (notice) => notice.drinkAmountMl != null && notice.at.day == env.now.day,
    );
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Pausar lembretes por hoje'));
    await tester.pumpAndSettle();
    expect(find.text('Pausar os lembretes até amanhã?'), findsOneWidget);
    await tester.tap(find.text('Pausar'));
    await tester.pumpAndSettle();

    expect(env.settings.settings.pausedUntil, DateTime(2026, 12, 30));
    expect(hasMoreToday(), isFalse);
    expect(find.text('Lembretes pausados até amanhã'), findsOneWidget);

    await tester.tap(find.byTooltip('Retomar lembretes'));
    await tester.pumpAndSettle();
    expect(env.settings.settings.pausedUntil, isNull);
    expect(hasMoreToday(), isTrue);
  });

  testWidgets('a pause from yesterday is over', (tester) async {
    env.settings.settings = ReminderSettings(
      pausedUntil: DateTime(2026, 12, 29),
    );
    await pumpScreen(tester);

    expect(find.byTooltip('Pausar lembretes por hoje'), findsOneWidget);
  });

  testWidgets('water follows the goal', (tester) async {
    double progress() =>
        tester.widget<TideBackground>(find.byType(TideBackground)).progress;
    await pumpScreen(tester);
    expect(progress(), 0);

    await submitOther(tester, '500');
    expect(progress(), 0.25);

    await submitOther(tester, '4', liters: true);
    expect(progress(), 1);
  });

  testWidgets('quick button adds an entry only after confirming', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilledButton, '300 ml'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar 300 ml?'), findsOneWidget);
    expect(env.drinks.entries, isEmpty);

    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();

    expect(total('300 ml'), findsOneWidget);
    expect(find.text('15:30'), findsOneWidget);
    expect(find.text('Nenhum registro hoje'), findsNothing);
  });

  testWidgets('cancelling the question saves nothing', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.widgetWithText(FilledButton, '500 ml'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Registrar 500 ml?'), findsNothing);
    expect(env.drinks.entries, isEmpty);
  });

  testWidgets('other amount accepts liters with comma', (tester) async {
    await pumpScreen(tester);

    await submitOther(tester, '1,5', liters: true);

    expect(total('1,5 L'), findsOneWidget);
    expect(env.drinks.entries.single.amountMl, 1500);
  });

  testWidgets('invalid amount shows an error and saves nothing', (
    tester,
  ) async {
    await pumpScreen(tester);

    await submitOther(tester, 'abc');

    expect(find.text('Informe de 1 ml a 5 L'), findsOneWidget);
    expect(env.drinks.entries, isEmpty);
  });

  testWidgets('delete button removes the entry', (tester) async {
    await env.drinks.add(500, env.now);
    await pumpScreen(tester);
    expect(total('500 ml'), findsOneWidget);

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();

    expect(total('0 ml'), findsOneWidget);
    expect(env.drinks.entries, isEmpty);
  });

  testWidgets('a deleted entry can be brought back', (tester) async {
    await env.drinks.add(500, env.now);
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();
    expect(find.text('500 ml apagados'), findsOneWidget);
    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect(total('500 ml'), findsOneWidget);
    expect(env.drinks.entries.single.createdAt, env.now);
  });

  testWidgets('the undo message does not wait for the notices', (tester) async {
    await env.drinks.add(500, env.now);
    await pumpScreen(tester);
    final slow = env.notifications.slow = Completer();

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();
    expect(find.text('Desfazer'), findsOneWidget);

    slow.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('the undo message goes away by itself', (tester) async {
    await env.drinks.add(500, env.now);
    await pumpScreen(tester);

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();

    expect(find.text('Desfazer'), findsNothing);
  });

  testWidgets('says so when a drink cannot be saved', (tester) async {
    await pumpScreen(tester);
    env.drinks.failing = true;

    await submitOther(tester, '300');

    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    expect(total('0 ml'), findsOneWidget);
  });

  testWidgets('says so when an entry cannot be deleted', (tester) async {
    await env.drinks.add(500, env.now);
    await pumpScreen(tester);
    env.drinks.failing = true;

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível apagar. Tente de novo.'),
      findsOneWidget,
    );
    expect(find.text('Desfazer'), findsNothing);
    expect(total('500 ml'), findsOneWidget);
  });

  testWidgets(
    'a saved drink is not reported as lost when only the notices fail',
    (tester) async {
      await pumpScreen(tester);
      env.notifications.failing = true;

      await submitOther(tester, '300');

      expect(total('300 ml'), findsOneWidget);
      expect(
        find.text('Registrado, mas os avisos não foram atualizados.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await env.drinks.add(500, env.now);

    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
  });
}
