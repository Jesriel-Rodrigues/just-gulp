import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/app.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/ui/today/widgets/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/calm_water.dart';
import '../../../testing/test_environment.dart';

void main() {
  late TestEnvironment env;

  setUp(() {
    env = TestEnvironment();
    env.preferences.preferences = const AppPreferences(welcomeDone: false);
    env.notifications.notifications = false;
  });

  Future<void> pumpApp(WidgetTester tester) async {
    calmWater(tester);
    await tester.pumpWidget(
      ProviderScope(overrides: env.overrides, child: const JustGulpApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester, [String label = 'Continuar']) async {
    await tester.scrollUntilVisible(
      find.text(label),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(label));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('asks for the permission only after explaining it', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Quanto você quer beber?'), findsOneWidget);
    await next(tester);
    expect(find.text('Quando posso avisar?'), findsOneWidget);
    await next(tester);
    expect(find.text('Posso mandar avisos?'), findsOneWidget);
    expect(env.notifications.notificationRequests, 0);

    await next(tester, 'Permitir avisos');

    expect(env.notifications.notificationRequests, 1);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(env.preferences.preferences.welcomeDone, isTrue);
  });

  testWidgets('the permission can be left for later', (tester) async {
    await pumpApp(tester);
    await next(tester);
    await next(tester);
    await next(tester, 'Agora não');

    expect(env.notifications.notificationRequests, 0);
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('choices made here are saved', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Meta diária'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '2500');
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text('2,5 L'), findsOneWidget);
    expect(env.settings.settings.dailyGoalMl, 2500);
  });

  testWidgets('back returns to the previous step', (tester) async {
    await pumpApp(tester);
    await next(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Quanto você quer beber?'), findsOneWidget);
  });

  testWidgets('does not come back once done', (tester) async {
    env.preferences.preferences = const AppPreferences(welcomeDone: true);
    await pumpApp(tester);

    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('fits a small screen with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpApp(tester);
    expect(tester.takeException(), isNull);
    await next(tester);
    expect(find.text('Quando posso avisar?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await next(tester);
    expect(tester.takeException(), isNull);
  });
}
