import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/history.dart';
import '../../today/view_models/today_view_model.dart';

class HistoryRange {
  const HistoryRange(this.period, this.day, {required this.isCurrent});

  final HistoryPeriod period;

  /// Any day inside the period shown.
  final DateTime day;
  final bool isCurrent;
}

final historyRangeProvider =
    NotifierProvider.autoDispose<HistoryRangeViewModel, HistoryRange>(
      HistoryRangeViewModel.new,
    );

class HistoryRangeViewModel extends Notifier<HistoryRange> {
  @override
  HistoryRange build() =>
      _range(HistoryPeriod.week, ref.watch(clockProvider)());

  void show(HistoryPeriod period) =>
      state = _range(period, ref.read(clockProvider)());

  void move(int steps) =>
      state = _range(state.period, movePeriod(state.period, state.day, steps));

  HistoryRange _range(HistoryPeriod period, DateTime day) => HistoryRange(
    period,
    day,
    isCurrent: periodDays(
      period,
      day,
    ).contains(dateOnly(ref.read(clockProvider)())),
  );
}

final historyProvider = FutureProvider.autoDispose<History>((ref) async {
  // Loads again whenever today's drinks change.
  ref.watch(todayViewModelProvider);
  final range = ref.watch(historyRangeProvider);
  final days = periodDays(range.period, range.day);
  return History(
    days: days,
    totals: await ref
        .watch(drinkRepositoryProvider)
        .dailyTotals(days.first, days.last),
  );
});
