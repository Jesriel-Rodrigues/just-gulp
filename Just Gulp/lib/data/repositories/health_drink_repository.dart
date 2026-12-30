import 'dart:async';

import '../../domain/models/drink_entry.dart';
import '../../ui/core/report_failure.dart';
import '../services/health_service.dart';
import 'drink_repository.dart';
import 'preferences_repository.dart';

const _timeout = Duration(seconds: 10);

/// Also sends every change to Health Connect, once that is turned on.
///
/// The app keeps its own copy, so a failure there never loses a drink, and
/// nobody has to wait for it.
class HealthDrinkRepository implements DrinkRepository {
  HealthDrinkRepository(this._drinks, this._preferences, this._health);

  final DrinkRepository _drinks;
  final PreferencesRepository _preferences;
  final HealthService _health;
  Future<void> _last = Future.value();

  /// The time is part of it because ids start again on a new installation.
  static String _idOf(DrinkEntry entry) =>
      'drink-${entry.createdAt.millisecondsSinceEpoch}-${entry.id}';

  @override
  Future<DrinkEntry> add(int amountMl, DateTime at) async {
    final entry = await _drinks.add(amountMl, at);
    _send(
      () => _health.addWater(_idOf(entry), entry.amountMl, entry.createdAt),
    );
    return entry;
  }

  @override
  Future<void> delete(DrinkEntry entry) async {
    await _drinks.delete(entry);
    _send(() => _health.deleteWater(_idOf(entry)));
  }

  /// Ends once every change so far was sent, or could not be.
  Future<void> get sent => _last;

  /// One at a time, so that deleting a drink never overtakes sending it.
  void _send(Future<void> Function() change) {
    _last = _last.then((_) async {
      try {
        if ((await _preferences.load()).healthConnect) {
          await change().timeout(_timeout);
        }
      } catch (error, stack) {
        reportFailure(error, stack);
      }
    });
  }

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) => _drinks.entriesOn(day);

  @override
  Future<int> totalOn(DateTime day) => _drinks.totalOn(day);

  @override
  Future<Map<DateTime, int>> dailyTotals(DateTime first, DateTime last) =>
      _drinks.dailyTotals(first, last);
}
