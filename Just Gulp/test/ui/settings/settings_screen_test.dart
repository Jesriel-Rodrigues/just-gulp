import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/ui/settings/widgets/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/localized_app.dart';
import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  Future<void> pumpScreen(
    WidgetTester tester, [
    ReminderSettings settings = const ReminderSettings(),
  ]) async {
    env = TestEnvironment(settings: settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: env.overrides,
        child: const LocalizedApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says how many reminders the chosen times give', (tester) async {
    await pumpScreen(tester);
    expect(find.text('15 lembretes por dia, das 8h às 22h'), findsOneWidget);

    await tester.tap(find.text('Lembretes'));
    await tester.pumpAndSettle();

    expect(find.text('Desligados'), findsOneWidget);
  });

  testWidgets('tells when the reminders are paused', (tester) async {
    await pumpScreen(
      tester,
      ReminderSettings(pausedUntil: DateTime(2026, 12, 30)),
    );
    expect(find.text('Lembretes pausados até amanhã'), findsOneWidget);

    await tester.tap(find.text('Lembretes'));
    await tester.pumpAndSettle();

    expect(find.text('Desligados'), findsOneWidget);
  });

  testWidgets('shows the current settings', (tester) async {
    await pumpScreen(tester);

    for (final text in ['08:00', '22:00', '1 h', '2 L', '21:00']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Quantidade padrão'),
        matching: find.text('200 ml'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('interval can be changed', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Intervalo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Intervalo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 h 30'));
    await tester.pumpAndSettle();

    expect(find.text('1 h 30'), findsOneWidget);
    expect(env.settings.settings.intervalMinutes, 90);
  });

  testWidgets('default amount can be changed', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Quantidade padrão'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '350');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('350 ml'), findsOneWidget);
    expect(env.settings.settings.defaultAmountMl, 350);
  });

  testWidgets('daily goal can be changed', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Meta diária'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2500');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('2,5 L'), findsOneWidget);
    expect(env.settings.settings.dailyGoalMl, 2500);
  });

  testWidgets('reminders can be turned off', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(env.settings.settings.enabled, isFalse);
  });

  testWidgets('a change that cannot be saved is undone and explained', (
    tester,
  ) async {
    await pumpScreen(tester);
    env.settings.failing = true;

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
  });

  testWidgets('a look that cannot be saved is undone and explained', (
    tester,
  ) async {
    await pumpScreen(tester);
    env.preferences.failing = true;

    await tester.scrollUntilVisible(find.text('Escuro'), 100);
    await tester.ensureVisible(find.text('Escuro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(
      find.text('Não foi possível salvar. Tente de novo.'),
      findsOneWidget,
    );
    final button = find.byType(SegmentedButton<AppTheme>);
    expect(tester.widget<SegmentedButton<AppTheme>>(button).selected, {
      AppTheme.system,
    });
  });

  Future<void> showAmounts(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.text('Adicionar'), 100);
    await tester.pumpAndSettle();
  }

  testWidgets('quick amounts can be added in order, without repeats', (
    tester,
  ) async {
    await pumpScreen(tester);
    for (final text in ['250', '300']) {
      await showAmounts(tester);
      await tester.tap(find.text('Adicionar'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), text);
      await tester.tap(find.text('Salvar'));
      await tester.pumpAndSettle();
    }

    expect(env.preferences.preferences.quickAmounts, [200, 250, 300, 500]);
  });

  testWidgets('quick amounts can be removed, but one always stays', (
    tester,
  ) async {
    await pumpScreen(tester);
    await showAmounts(tester);

    await tester.tap(find.byTooltip('Remover 200 ml'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover 300 ml'));
    await tester.pumpAndSettle();

    expect(env.preferences.preferences.quickAmounts, [500]);
    expect(find.byTooltip('Remover 500 ml'), findsNothing);
  });

  testWidgets('summary before the start shows an error', (tester) async {
    await pumpScreen(tester);

    await tester.ensureVisible(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Resumo do dia'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '0');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('O resumo precisa ser depois do início'), findsOneWidget);
    expect(env.settings.settings.summaryMinutes, 1260);
  });

  testWidgets('start after end shows an error and keeps the old value', (
    tester,
  ) async {
    const settings = ReminderSettings(startMinutes: 480, endMinutes: 540);
    await pumpScreen(tester, settings);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '10');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('O início precisa ser antes do fim'), findsOneWidget);
    expect(find.text('08:00'), findsOneWidget);
    expect(env.settings.settings, settings);
  });
}
