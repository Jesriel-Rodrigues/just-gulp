import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/repositories/health_drink_repository.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/models/drink_entry.dart';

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

  test('sends only water', () async {
    final coffee = await repository.add(200, now, kind: DrinkKind.coffee);
    await repository.add(300, now);
    await repository.sent;
    expect(health.water.values, [300]);

    await repository.delete(coffee);
    await repository.sent;
    expect(health.water.values, [300]);
    expect(drinks.entries.single.kind, DrinkKind.water);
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

  group('while Health Connect is slow', () {
    late Completer<void> slow;
    setUp(() => slow = health.slow = Completer());

    /// Lets everything that is not waiting for [slow] end.
    Future<void> settle() => pumpEventQueue();

    test('the drink is not held back', () async {
      await repository.add(200, now).timeout(const Duration(seconds: 1));

      expect(drinks.entries, hasLength(1));
    });

    test('other drinks are still sent', () async {
      await repository.add(200, now);
      await settle();
      health.slow = null;
      await repository.add(300, now);
      await settle();

      expect(health.water.values, [300]);
    });

    test('a drink deleted meanwhile does not stay there', () async {
      final entry = await repository.add(200, now);
      await settle();
      await repository.delete(entry);
      await settle();

      slow.complete();
      await repository.sent;

      expect(health.water, isEmpty);
    });

    test('nor when it is deleted from another isolate', () async {
      // The app and the notification button each have their own repository.
      final other = HealthDrinkRepository(drinks, preferences, health);
      final entry = await repository.add(200, now);
      await settle();
      await other.delete(entry);
      await other.sent;

      slow.complete();
      await repository.sent;

      expect(health.water, isEmpty);
    });
  });
}
