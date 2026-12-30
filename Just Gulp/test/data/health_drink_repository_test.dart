import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/health_drink_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';

import '../../testing/fakes/fake_health_service.dart';
import '../../testing/fakes/fake_repositories.dart';

void main() {
  final now = DateTime(2026, 12, 29, 15, 30);
  late FakeDrinkRepository drinks;
  late FakePreferencesRepository preferences;
  late FakeHealthService health;
  late HealthDrinkRepository repository;

  setUp(() {
    drinks = FakeDrinkRepository();
    preferences = FakePreferencesRepository()
      ..preferences = const AppPreferences(healthConnect: true);
    health = FakeHealthService();
    repository = HealthDrinkRepository(drinks, preferences, health);
  });

  test('sends each drink and deletes only the one deleted here', () async {
    final first = await repository.add(200, now);
    await repository.add(300, now);
    await repository.sent;
    expect(health.water.values, [200, 300]);

    await repository.delete(first);
    await repository.sent;

    expect(health.water.values, [300]);
    expect(drinks.entries.single.amountMl, 300);
  });

  test('sends nothing while turned off', () async {
    preferences.preferences = const AppPreferences();
    await repository.add(200, now);
    await repository.sent;

    expect(health.water, isEmpty);
    expect(drinks.entries, hasLength(1));
  });

  test('a failure there keeps the change made here', () async {
    health.failing = true;
    final entry = await repository.add(200, now);
    expect(drinks.entries, hasLength(1));

    await repository.delete(entry);
    await repository.sent;
    expect(drinks.entries, isEmpty);
  });

  test('a slow Health Connect does not hold the drink back', () async {
    final slow = health.slow = Completer();
    final entry = await repository
        .add(200, now)
        .timeout(const Duration(seconds: 1));
    expect(drinks.entries, hasLength(1));

    // Undone before Health Connect got the drink: it must not stay there.
    await repository.delete(entry).timeout(const Duration(seconds: 1));
    slow.complete();
    await repository.sent;
    expect(health.water, isEmpty);
  });

  testWidgets('a call that never ends does not stop the next ones', (
    tester,
  ) async {
    // Created here to follow the test's clock.
    repository = HealthDrinkRepository(drinks, preferences, health);
    health.slow = Completer();
    await repository.add(200, now);
    await tester.pump();
    health.slow = null;
    await repository.add(300, now);

    await tester.pump(const Duration(seconds: 30));

    expect(health.water.values, [300]);
  });
}
