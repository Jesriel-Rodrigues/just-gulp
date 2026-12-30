import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:just_gulp/ui/history/widgets/history_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/localized_app.dart';
import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  setUp(() async {
    env = TestEnvironment();
    await env.drinks.add(1000, DateTime(2026, 12, 28, 9));
    await env.drinks.add(2100, DateTime(2026, 12, 29, 9));
    await env.drinks.add(600, DateTime(2026, 12, 22, 9));
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: env.overrides,
        child: LocalizedApp(
          theme: buildTheme(Brightness.light),
          home: const HistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows this week with average and goal days', (tester) async {
    await pumpScreen(tester);

    expect(find.text('27 dez – 2 jan'), findsOneWidget);
    expect(find.text('1,55 L'), findsOneWidget);
    expect(find.text('1 de 2'), findsOneWidget);
    expect(find.text('ter, 29 dez'), findsOneWidget);
    expect(find.text('2,1 L'), findsOneWidget);
  });

  testWidgets('goes back a week but not into the future', (tester) async {
    await pumpScreen(tester);
    IconButton button(String tooltip) => tester.widget(
      find.ancestor(
        of: find.byTooltip(tooltip),
        matching: find.byType(IconButton),
      ),
    );
    expect(button('Próximo período').onPressed, isNull);

    await tester.tap(find.byTooltip('Período anterior'));
    await tester.pumpAndSettle();

    expect(find.text('20 dez – 26 dez'), findsOneWidget);
    expect(find.text('ter, 22 dez'), findsOneWidget);
    expect(button('Próximo período').onPressed, isNotNull);
  });

  testWidgets('shows the month', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Mês'));
    await tester.pumpAndSettle();

    expect(find.text('Dezembro de 2026'), findsOneWidget);
    expect(find.text('1 de 3'), findsOneWidget);
  });

  testWidgets('tapping a bar shows that day', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.bySemanticsLabel('seg, 28 dez: 1 L'));
    await tester.pumpAndSettle();

    expect(find.text('seg, 28 dez: 1 L'), findsOneWidget);
  });

  testWidgets('an empty period says so', (tester) async {
    env.drinks.entries.clear();
    await pumpScreen(tester);

    expect(find.text('Nenhum registro neste período'), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpScreen(tester);

    expect(tester.takeException(), isNull);
  });
}
