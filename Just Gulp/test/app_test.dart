import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/achievements.dart';
import 'package:just_gulp/app.dart';
import 'package:just_gulp/data/services/health_service.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/reminder_schedule.dart';
import 'package:just_gulp/ui/settings/view_models/settings_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/calm_water.dart';
import '../testing/localized_app.dart';
import '../testing/test_environment.dart';

void main() {
  const notificationsOff = 'As notificações estão desligadas';
  const mayBeLate = 'Os lembretes podem atrasar';
  late TestEnvironment env;

  setUp(() => env = TestEnvironment());

  Future<void> pumpApp(WidgetTester tester) async {
    calmWater(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: env.overrides, child: const JustGulpApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> returnToForeground(WidgetTester tester) async {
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
  }

  testWidgets('opening schedules reminders and summaries', (tester) async {
    await pumpApp(tester);

    expect(env.notifications.scheduled.length, 15 + 7);
    expect(find.text(notificationsOff), findsNothing);
    expect(find.text(mayBeLate), findsNothing);
  });

  testWidgets(
    'denied notifications shows banner and drinks can still be added',
    (tester) async {
      env.notifications.notifications = false;
      await pumpApp(tester);

      expect(env.notifications.notificationRequests, 1);
      expect(find.text(notificationsOff), findsOneWidget);
      await tester.tap(find.text('Abrir configurações'));
      expect(env.notifications.settingsOpened, 1);

      await tester.tap(find.text('200 ml'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(env.drinks.entries.single.amountMl, 200);
    },
  );

  testWidgets(
    'returning to foreground picks up granted exact alarms and new drinks',
    (tester) async {
      env.notifications.exactAlarms = false;
      await pumpApp(tester);
      expect(find.text(mayBeLate), findsOneWidget);
      await tester.tap(find.text('Permitir'));
      expect(env.notifications.exactAlarmRequests, 1);

      env.notifications.exactAlarms = true;
      env.notifications.scheduled.clear();
      await env.drinks.add(300, env.now);
      await returnToForeground(tester);

      expect(find.text(mayBeLate), findsNothing);
      expect(env.notifications.scheduled.length, 15 + 7);
      expect(
        env.notifications.scheduled[summaryId(env.now)]!.body,
        'Você bebeu 300 ml de 2 L.',
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('today-total')),
          matching: find.text('300 ml'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('night mode can be chosen and is remembered', (tester) async {
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    await pumpApp(tester);
    expect(brightness(), Brightness.light);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Escuro'), 100);
    await tester.ensureVisible(find.text('Escuro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(brightness(), Brightness.dark);
    expect(env.preferences.preferences.theme, AppTheme.dark);
  });

  testWidgets('home widget follows the drinks and the goal', (tester) async {
    // As tall as a phone, so that no message covers the list.
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    expect(env.homeWidget.shown!.totalMl, 0);

    env.shortcuts.onDrink!(300);
    await tester.pumpAndSettle();
    expect(env.homeWidget.shown!.totalMl, 300);

    await tester.tap(find.byTooltip('Apagar registro'));
    await tester.pumpAndSettle();
    expect(env.homeWidget.shown!.totalMl, 0);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(JustGulpApp)),
    );
    await container
        .read(settingsViewModelProvider.notifier)
        .updateSettings(env.settings.settings.copyWith(chosenGoalMl: 3000));
    expect(env.homeWidget.shown!.goalMl, 3000);
  });

  testWidgets('tells once what was just earned', (tester) async {
    await pumpApp(tester);
    expect(find.textContaining('conquista'), findsNothing);

    await tester.tap(find.text('200 ml'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    expect(find.text('Nova conquista: Primeiro registro'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    await returnToForeground(tester);
    expect(find.textContaining('conquista'), findsNothing);
  });

  testWidgets('tells all at once what the history had already earned', (
    tester,
  ) async {
    for (var i = 1; i < 5; i++) {
      await env.drinks.add(2000, env.now.subtract(Duration(days: i)));
    }
    await pumpApp(tester);
    expect(find.text('3 conquistas novas'), findsOneWidget);

    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(find.text('Desafios'), findsOneWidget);
  });

  testWidgets('opens the achievements only once', (tester) async {
    await env.drinks.add(200, env.now);
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Conquistas'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Desafios'), findsNothing);
  });

  testWidgets('a challenge and an achievement are told apart', (tester) async {
    for (var i = 0; i < 7; i++) {
      await env.drinks.add(2000, env.now.subtract(Duration(days: i)));
    }
    env.achievements
      ..earnedAt.addAll({
        for (final achievement in Achievement.values)
          if (achievement != Achievement.streak7) achievement: env.now,
      })
      ..active = (
        challenge: Challenge.weekOnGoal,
        startedAt: env.now.subtract(const Duration(days: 6)),
      );
    await pumpApp(tester);
    expect(find.text('Desafio concluído: Semana na meta'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(
      find.text('Nova conquista: 7 dias seguidos na meta'),
      findsOneWidget,
    );
  });

  testWidgets('lowering the goal for a moment earns nothing of the past', (
    tester,
  ) async {
    for (var i = 1; i < 9; i++) {
      await env.drinks.add(500, env.now.subtract(Duration(days: i)));
    }
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(JustGulpApp)),
    );
    await container
        .read(settingsViewModelProvider.notifier)
        .updateSettings(env.settings.settings.copyWith(chosenGoalMl: 500));
    await tester.pumpAndSettle();

    expect(env.achievements.earnedAt.keys, [Achievement.firstDrink]);
  });

  testWidgets('home widget failing does not stop the notices', (tester) async {
    env.homeWidget.failing = true;
    await pumpApp(tester);

    expect(env.notifications.scheduled.length, 15 + 7);
  });

  testWidgets('settings left open tell when the pause is over', (tester) async {
    env.settings.settings = env.settings.settings.copyWith(
      pausedUntil: DateTime(2026, 12, 30),
    );
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    expect(find.text('Lembretes pausados até amanhã'), findsOneWidget);

    env.now = DateTime(2026, 12, 30, 9);
    await returnToForeground(tester);

    expect(find.text('15 lembretes por dia, das 8h às 22h'), findsOneWidget);
  });

  Future<void> toggleHealth(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Health Connect'), 100);
    await tester.ensureVisible(find.text('Health Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Health Connect'));
    await tester.pumpAndSettle();
  }

  bool healthOn(WidgetTester tester) => tester
      .widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, 'Health Connect'),
      )
      .value;

  testWidgets('Health Connect turns on once allowed', (tester) async {
    await pumpApp(tester);
    await toggleHealth(tester);

    expect(env.preferences.preferences.healthConnect, isTrue);
    expect(healthOn(tester), isTrue);
  });

  testWidgets('Health Connect shows off after losing the permission', (
    tester,
  ) async {
    await pumpApp(tester);
    await toggleHealth(tester);

    env.health.access = HealthAccess.denied;
    await returnToForeground(tester);

    expect(healthOn(tester), isFalse);
  });

  for (final (access, message) in [
    (HealthAccess.denied, 'Sem a permissão'),
    (HealthAccess.notInstalled, 'Instale o Health Connect'),
    (HealthAccess.unavailable, 'não funciona neste celular'),
  ]) {
    testWidgets('Health Connect stays off when ${access.name}', (tester) async {
      env.health.access = access;
      await pumpApp(tester);
      await toggleHealth(tester);

      expect(find.textContaining(message), findsOneWidget);
      expect(env.preferences.preferences.healthConnect, isFalse);
      expect(
        env.health.storeOpened,
        access == HealthAccess.notInstalled ? 1 : 0,
      );
    });
  }

  testWidgets('icon shortcut logs its amount from any screen', (tester) async {
    await pumpApp(tester);
    expect(env.shortcuts.labels, ['Bebi 200 ml']);
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();

    env.shortcuts.onDrink!(200);
    await tester.pumpAndSettle();

    expect(env.drinks.entries.single.amountMl, 200);
    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('200 ml registrados'), findsOneWidget);
  });

  testWidgets('icon shortcut tells when the drink was not saved', (
    tester,
  ) async {
    await pumpApp(tester);
    env.drinks.failing = true;

    env.shortcuts.onDrink!(200);
    await tester.pumpAndSettle();

    expect(find.text(ptTexts.l10n.saveFailed), findsOneWidget);
  });

  testWidgets('icon shortcut follows the default amount', (tester) async {
    await pumpApp(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(JustGulpApp)),
    );
    await container
        .read(settingsViewModelProvider.notifier)
        .updateSettings(env.settings.settings.copyWith(chosenAmountMl: 350));
    await tester.pumpAndSettle();

    expect(env.shortcuts.labels.last, 'Bebi 350 ml');
  });

  testWidgets('help explains how to free the reminders on each brand', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Os lembretes não chegam?'), 100);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Os lembretes não chegam?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sem restrições'), findsNothing);

    await tester.tap(find.text('Xiaomi, Redmi e POCO'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Sem restrições'), findsOneWidget);
  });

  testWidgets('history opens and includes a drink added later', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum registro neste período'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('300 ml'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Histórico'));
    await tester.pumpAndSettle();
    expect(find.text('ter, 29 dez'), findsOneWidget);
  });

  testWidgets('settings open from the today screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();

    expect(find.text('Quantidade padrão'), findsOneWidget);
  });
}
