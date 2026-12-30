import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/ui/core/pressable.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int presses;

  Future<void> pumpButton(
    WidgetTester tester, {
    bool reduceMotion = false,
  }) async {
    presses = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Center(
            child: Pressable(
              onPressed: () => presses++,
              builder: (onPressed) =>
                  FilledButton(onPressed: onPressed, child: const Text('ok')),
            ),
          ),
        ),
      ),
    );
  }

  double scale(WidgetTester tester) => tester
      .widget<ScaleTransition>(
        find.descendant(
          of: find.byType(Pressable),
          matching: find.byType(ScaleTransition),
        ),
      )
      .scale
      .value;

  testWidgets('shrinks while held and grows back on release', (tester) async {
    await pumpButton(tester);
    expect(scale(tester), 1);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('ok')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scale(tester), lessThan(0.95));

    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(tester), 1);
    expect(presses, 1);
  });

  testWidgets('a quick tap still shows the full shrink', (tester) async {
    await pumpButton(tester);

    await tester.tap(find.text('ok'));
    var smallest = 1.0;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (scale(tester) < smallest) smallest = scale(tester);
    }

    expect(smallest, lessThan(0.95));
    await tester.pumpAndSettle();
    expect(scale(tester), 1);
  });

  testWidgets('vibrates on tap', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpButton(tester);

    await tester.tap(find.text('ok'));
    await tester.pumpAndSettle();

    expect(calls, contains('HapticFeedback.vibrate'));
  });

  testWidgets('does not move when the system asks for less motion', (
    tester,
  ) async {
    await pumpButton(tester, reduceMotion: true);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('ok')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scale(tester), 1);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(presses, 1);
  });
}
