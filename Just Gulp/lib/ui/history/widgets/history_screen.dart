import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/goal.dart';
import '../../../domain/history.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../l10n/app_texts.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/history_view_model.dart';
import 'history_chart.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(historyRangeProvider);
    final viewModel = ref.read(historyRangeProvider.notifier);
    final goalMl =
        (ref.watch(settingsViewModelProvider).value ?? const ReminderSettings())
            .dailyGoalMl;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.history)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<HistoryPeriod>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: HistoryPeriod.week,
                  label: Text(context.l10n.week),
                ),
                ButtonSegment(
                  value: HistoryPeriod.month,
                  label: Text(context.l10n.month),
                ),
              ],
              selected: {range.period},
              onSelectionChanged: (selection) =>
                  viewModel.show(selection.single),
            ),
            const SizedBox(height: 8),
            _PeriodBar(range, onMove: viewModel.move),
            switch (ref.watch(historyProvider)) {
              AsyncValue(:final value?) => _HistoryContent(
                // A new period starts with no day selected.
                key: ValueKey(value.days.first),
                history: value,
                goalMl: goalMl,
              ),
              AsyncError() => Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text(context.l10n.historyNotLoaded)),
              ),
              _ => const SizedBox(height: 240),
            },
          ],
        ),
      ),
    );
  }
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar(this.range, {required this.onMove});

  final HistoryRange range;
  final void Function(int steps) onMove;

  @override
  Widget build(BuildContext context) {
    final days = periodDays(range.period, range.day);
    return Row(
      children: [
        IconButton(
          tooltip: context.l10n.previousPeriod,
          icon: const Icon(Icons.chevron_left),
          onPressed: () => onMove(-1),
        ),
        Expanded(
          child: Text(
            switch (range.period) {
              HistoryPeriod.week => context.texts.dayRange(
                days.first,
                days.last,
              ),
              HistoryPeriod.month => context.texts.month(range.day),
            },
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: context.l10n.nextPeriod,
          icon: const Icon(Icons.chevron_right),
          onPressed: range.isCurrent ? null : () => onMove(1),
        ),
      ],
    );
  }
}

class _HistoryContent extends StatefulWidget {
  const _HistoryContent({
    super.key,
    required this.history,
    required this.goalMl,
  });

  final History history;
  final int goalMl;

  @override
  State<_HistoryContent> createState() => _HistoryContentState();
}

class _HistoryContentState extends State<_HistoryContent> {
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final history = widget.history;
    final goalMl = widget.goalMl;
    if (history.totals.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: Text(context.l10n.noDrinksInPeriod)),
      );
    }
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Figure(
              value: context.texts.volume(
                history.averageMl(context.texts.measure),
              ),
              label: context.l10n.averagePerDay,
            ),
            const SizedBox(width: 16),
            _Figure(
              value: context.l10n.countOf(
                history.daysOnGoal(goalMl, context.texts.measure),
                history.totals.length,
              ),
              label: context.l10n.daysOnGoal,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HistoryChart(
                  history: history,
                  goalMl: goalMl,
                  selected: selected,
                  onSelected: (day) => setState(() => _selected = day),
                ),
                const SizedBox(height: 12),
                Text(
                  selected == null
                      ? context.l10n.tapBar
                      : '${context.texts.day(selected)}: '
                            '${context.texts.volume(history.totalOn(selected))}',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              for (final day in history.days.reversed)
                if (history.totals[day] case final total?)
                  ListTile(
                    title: Text(context.texts.day(day)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (goalReached(
                          total,
                          goalMl,
                          context.texts.measure,
                        )) ...[
                          Icon(
                            Icons.check_circle,
                            size: 20,
                            semanticLabel: context.l10n.goalMetLabel,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          context.texts.volume(total),
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        Text(label),
      ],
    ),
  );
}
