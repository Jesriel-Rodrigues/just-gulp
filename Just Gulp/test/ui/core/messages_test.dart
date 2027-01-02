import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/messages.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ScaffoldMessengerState messenger;
  var seen = 0;

  void news(String text) =>
      showNews(messenger, text, actionLabel: 'see', onAction: () => seen++);

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    messenger = tester.state(find.byType(ScaffoldMessenger));
  }

  Future<void> timePasses(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  }

  testWidgets('news waits for the message on screen', (tester) async {
    await pumpApp(tester);
    showMessage(messenger, 'logged');
    news('news');
    await tester.pumpAndSettle();
    expect(find.text('logged'), findsOneWidget);

    await timePasses(tester);
    expect(find.text('news'), findsOneWidget);

    await timePasses(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a new message passes the news waiting in line', (tester) async {
    await pumpApp(tester);
    showMessage(messenger, 'logged');
    news('news');
    await tester.pumpAndSettle();

    showMessage(messenger, 'deleted');
    await tester.pumpAndSettle();
    expect(find.text('deleted'), findsOneWidget);

    await timePasses(tester);
    expect(find.text('news'), findsOneWidget);
    await timePasses(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('news comes back after the message that replaced it', (
    tester,
  ) async {
    await pumpApp(tester);
    news('news');
    await tester.pumpAndSettle();
    showMessage(messenger, 'yesterday');
    await tester.pumpAndSettle();
    expect(find.text('yesterday'), findsOneWidget);

    await timePasses(tester);
    expect(find.text('news'), findsOneWidget);
    await tester.tap(find.text('see'));
    await tester.pumpAndSettle();

    showMessage(messenger, 'other');
    await tester.pumpAndSettle();
    await timePasses(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('seeing one piece of news dismisses the others', (tester) async {
    await pumpApp(tester);
    seen = 0;
    news('first');
    news('second');
    await tester.pumpAndSettle();

    await tester.tap(find.text('see'));
    await tester.pumpAndSettle();

    expect(seen, 1);
    expect(find.byType(SnackBar), findsNothing);
  });
}
