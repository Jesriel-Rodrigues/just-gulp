import 'dart:isolate';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../data/repositories/drink_repository.dart';
import '../../../domain/history.dart';
import '../../../domain/models/drink_entry.dart';
import '../../../notifications/notification_action_handler.dart';
import '../../../notifications/reminder_sync.dart';
import '../../core/report_failure.dart';

class TodayState {
  const TodayState(this.entries);

  /// Newest first.
  final List<DrinkEntry> entries;

  int get totalMl => totalOf(entries);
}

enum ChangeResult {
  done,

  /// The drink was changed, but the notices still use the old total.
  noticesFailed,
  failed,
}

final todayViewModelProvider =
    AsyncNotifierProvider<TodayViewModel, TodayState>(TodayViewModel.new);

class TodayViewModel extends AsyncNotifier<TodayState> {
  @override
  Future<TodayState> build() {
    _listenToBackgroundChanges();
    return _load();
  }

  DrinkRepository get _drinks => ref.read(drinkRepositoryProvider);
  ReminderSync get _sync => ref.read(reminderSyncProvider);

  /// Saves a drink at [at], or now when it is not given.
  ///
  /// [onSaved] runs before the notices are updated, which can take seconds.
  Future<ChangeResult> add(
    int amountMl, {
    DateTime? at,
    DrinkKind kind = DrinkKind.water,
    void Function()? onSaved,
  }) {
    final now = ref.read(clockProvider)();
    final time = at ?? now;
    return _change(
      () => _drinks.add(amountMl, time, kind: kind),
      dateOnly(time) == dateOnly(now) ? _sync.drinkAdded : _sync.drinksChanged,
      onSaved,
    );
  }

  Future<ChangeResult> delete(DrinkEntry entry, {void Function()? onSaved}) =>
      _change(() => _drinks.delete(entry), _sync.drinksChanged, onSaved);

  /// Saves a deleted entry again, at the time it was drunk.
  Future<ChangeResult> restore(DrinkEntry entry) => _change(
    () => _drinks.add(entry.amountMl, entry.createdAt, kind: entry.kind),
    _sync.drinksChanged,
  );

  Future<ChangeResult> _change(
    Future<void> Function() change,
    Future<void> Function() updateNotices, [
    void Function()? onSaved,
  ]) async {
    try {
      await change();
    } catch (error, stack) {
      reportFailure(error, stack);
      return ChangeResult.failed;
    }
    try {
      await refresh();
    } catch (error, stack) {
      reportFailure(error, stack);
      // It was saved: saying otherwise would make the person log it twice.
      ref.invalidateSelf();
    }
    onSaved?.call();
    try {
      await updateNotices();
    } catch (error, stack) {
      reportFailure(error, stack);
      return ChangeResult.noticesFailed;
    }
    return ChangeResult.done;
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
  ///
  /// Only on screen: in the background the app may not know yet that the
  /// language of the phone changed, and coming back writes everything anyway.
  Future<void> _onBackgroundChange() async {
    await refresh();
    if (!ref.mounted || !ref.read(appVisibleProvider)()) return;
    await ref.read(reminderSyncProvider).drinksChanged();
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
