import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/achievements.dart';
import 'package:just_gulp/ui/achievements/widgets/achievements_screen.dart';
import 'package:just_gulp/ui/core/theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/localized_app.dart';
import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  setUp(() => env = TestEnvironment());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 4200);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: env.overrides,
        child: LocalizedApp(
          theme: buildTheme(Brightness.light),
          home: const AchievementsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addDaysOnGoal(int days) async {
    for (var i = 0; i < days; i++) {
      await env.drinks.add(2000, env.now.subtract(Duration(days: i)));
    }
  }

  testWidgets('shows what was earned and how far the others are', (
    tester,
  ) async {
    await addDaysOnGoal(4);
    await pumpScreen(tester);

    expect(find.text('3 de 9'), findsOneWidget);
    expect(find.text('4 de 7 dias'), findsOneWidget);
    expect(find.text('8 L de 10 L'), findsOneWidget);
    expect(find.text('29 dez 2026'), findsNWidgets(3));
    expect(find.byIcon(Icons.lock_outline), findsNWidgets(6));
    expect(find.bySemanticsLabel(RegExp('^Bloqueada')), findsNWidgets(6));
  });

  testWidgets('what was earned stays after the drinks are deleted', (
    tester,
  ) async {
    env.achievements.earnedAt[Achievement.streak30] = DateTime(2026, 11, 3);
    await pumpScreen(tester);

    expect(find.text('1 de 9'), findsOneWidget);
    expect(find.text('3 nov 2026'), findsOneWidget);
  });

  testWidgets('starts a challenge and gives it up', (tester) async {
    await addDaysOnGoal(3);
    await pumpScreen(tester);

    await tester.tap(find.text('Começar').first);
    await tester.pumpAndSettle();
    expect(env.achievements.active?.challenge, Challenge.weekOnGoal);
    expect(find.text('1 de 7 dias'), findsOneWidget);

    await tester.tap(find.text('Desistir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desistir').last);
    await tester.pumpAndSettle();
    expect(env.achievements.active, isNull);
    expect(find.text('Começar'), findsNWidgets(3));
  });

  testWidgets('asks before switching challenges', (tester) async {
    env.achievements.active = (
      challenge: Challenge.weekOnGoal,
      startedAt: env.now,
    );
    await pumpScreen(tester);

    await tester.tap(find.text('Começar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(env.achievements.active!.challenge, Challenge.weekOnGoal);

    await tester.tap(find.text('Começar').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trocar'));
    await tester.pumpAndSettle();
    expect(env.achievements.active!.challenge, Challenge.earlyMornings);
  });

  testWidgets('a challenge done while away is counted', (tester) async {
    for (var i = 2; i < 9; i++) {
      await env.drinks.add(2000, env.now.subtract(Duration(days: i)));
    }
    env.achievements.active = (
      challenge: Challenge.weekOnGoal,
      startedAt: env.now.subtract(const Duration(days: 8)),
    );
    await pumpScreen(tester);

    expect(find.text('Concluído 1 vez'), findsOneWidget);
    expect(env.achievements.active, isNull);
  });

  testWidgets('tells when a challenge could not be saved', (tester) async {
    env.achievements.failing = true;
    await pumpScreen(tester);

    await tester.tap(find.text('Começar').first);
    await tester.pumpAndSettle();

    expect(find.text(ptTexts.l10n.saveFailed), findsOneWidget);
  });
}
