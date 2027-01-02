import '../../domain/models/drink_entry.dart';
import '../../ui/core/report_failure.dart';
import '../services/health_service.dart';
import 'drink_repository.dart';
import 'preferences_repository.dart';

/// Also sends every change to the water drunk to Health Connect, once that is
/// turned on. Other drinks stay in the app.
///
/// The app keeps its own copy, so a failure there never loses a drink, and
/// nobody has to wait for it.
class HealthDrinkRepository implements DrinkRepository {
  HealthDrinkRepository(this._drinks, this._preferences, this._health);

  final DrinkRepository _drinks;
  final PreferencesRepository _preferences;
  final HealthService _health;
  final _sending = <Future<void>>{};

  /// The time is part of it because ids start again on a new installation.
  static String _idOf(DrinkEntry entry) =>
      'drink-${entry.createdAt.millisecondsSinceEpoch}-${entry.id}';

  @override
  Future<DrinkEntry> add(
    int amountMl,
    DateTime at, {
    DrinkKind kind = DrinkKind.water,
  }) async {
    final entry = await _drinks.add(amountMl, at, kind: kind);
    if (kind != DrinkKind.water) return entry;
    _send(() async {
      await _health.addWater(_idOf(entry), entry.amountMl, entry.createdAt);
      // It may have been deleted meanwhile, here or in another isolate, when
      // there was still nothing in Health Connect to delete.
      if (!(await _drinks.entriesOn(at)).contains(entry)) {
        await _health.deleteWater(_idOf(entry));
      }
    });
    return entry;
  }

  @override
  Future<void> delete(DrinkEntry entry) async {
    await _drinks.delete(entry);
    if (entry.kind == DrinkKind.water) {
      _send(() => _health.deleteWater(_idOf(entry)));
    }
  }

  /// Ends once every change so far was sent, or could not be.
  Future<void> get sent => Future.wait(_sending.toList());

  void _send(Future<void> Function() change) {
    late final Future<void> sending;
    sending = _sendIfOn(change).whenComplete(() => _sending.remove(sending));
    _sending.add(sending);
  }

  Future<void> _sendIfOn(Future<void> Function() change) async {
    try {
      if ((await _preferences.load()).healthConnect) await change();
    } catch (error, stack) {
      reportFailure(error, stack);
    }
  }

  @override
  Future<List<DrinkEntry>> entriesOn(DateTime day) => _drinks.entriesOn(day);

  @override
  Future<List<DrinkEntry>> entriesBetween(DateTime first, DateTime last) =>
      _drinks.entriesBetween(first, last);

  @override
  Future<int> totalOn(DateTime day) => _drinks.totalOn(day);

  @override
  Future<Map<DateTime, int>> dailyTotals(DateTime first, DateTime last) =>
      _drinks.dailyTotals(first, last);
}
