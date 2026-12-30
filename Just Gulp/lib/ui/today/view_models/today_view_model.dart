import 'dart:isolate';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/models/drink_entry.dart';
import '../../../notifications/notification_action_handler.dart';
import '../../../notifications/reminder_sync.dart';

class TodayState {
  const TodayState(this.entries);

  /// Newest first.
  final List<DrinkEntry> entries;

  int get totalMl => entries.fold(0, (total, entry) => total + entry.amountMl);
}

final todayViewModelProvider =
    AsyncNotifierProvider<TodayViewModel, TodayState>(TodayViewModel.new);

class TodayViewModel extends AsyncNotifier<TodayState> {
  @override
  Future<TodayState> build() {
    _listenToBackgroundChanges();
    return _load();
  }

  Future<void> add(int amountMl) async {
    final now = ref.read(clockProvider)();
    await ref.read(drinkRepositoryProvider).add(amountMl, now);
    await refresh();
    await ref.read(reminderSyncProvider).drinkAdded();
  }

  Future<void> delete(int id) async {
    await ref.read(drinkRepositoryProvider).delete(id);
    await refresh();
    await ref.read(reminderSyncProvider).updateTodaySummary();
  }

  /// Saves a deleted entry again, at the time it was drunk.
  Future<void> restore(DrinkEntry entry) async {
    await ref
        .read(drinkRepositoryProvider)
        .add(entry.amountMl, entry.createdAt);
    await refresh();
    await ref.read(reminderSyncProvider).updateTodaySummary();
  }

  Future<void> refresh() async {
    final next = await _load();
    if (ref.mounted) state = AsyncData(next);
  }

  Future<TodayState> _load() async {
    final now = ref.read(clockProvider)();
    return TodayState(await ref.read(drinkRepositoryProvider).entriesOn(now));
  }

  /// Rewrites the summary too, as a sync running meanwhile may have scheduled it
  /// with the total from before this drink.
  Future<void> _onBackgroundChange() async {
    await refresh();
    if (ref.mounted) await ref.read(reminderSyncProvider).updateTodaySummary();
  }

  /// Notification buttons save drinks from another isolate, which then sends a
  /// message to this port.
  void _listenToBackgroundChanges() {
    final port = ReceivePort()..listen((_) => _onBackgroundChange());
    IsolateNameServer.removePortNameMapping(drinksChangedPort);
    IsolateNameServer.registerPortWithName(port.sendPort, drinksChangedPort);
    ref.onDispose(port.close);
  }
}
