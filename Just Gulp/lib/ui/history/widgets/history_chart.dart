import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../domain/goal.dart';
import '../../../domain/history.dart';
import '../../../l10n/app_texts.dart';
import '../../core/theme.dart';

const _plotHeight = 180.0;
const _maxBarWidth = 24.0;

/// One bar per day, with the goal as a dashed line.
class HistoryChart extends StatelessWidget {
  const HistoryChart({
    super.key,
    required this.history,
    required this.goalMl,
    required this.selected,
    required this.onSelected,
  });

  final History history;
  final int goalMl;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final texts = context.texts;
    final tide = theme.extension<TideColors>()!;
    final labels = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final highest = history.totals.values.fold(goalMl, max) * 1.08;
    final week = history.days.length == 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(texts.l10n.goalLine(texts.volume(goalMl)), style: labels),
        const SizedBox(height: 4),
        SizedBox(
          height: _plotHeight,
          child: CustomPaint(
            foregroundPainter: _GoalLinePainter(
              goalMl / highest,
              theme.colorScheme.onSurfaceVariant,
            ),
            child: Row(
              children: [
                for (final day in history.days)
                  Expanded(
                    child: _Bar(
                      label:
                          '${texts.day(day)}: '
                          '${texts.volume(history.totalOn(day))}',
                      height: _plotHeight * history.totalOn(day) / highest,
                      color:
                          goalReached(
                            history.totalOn(day),
                            goalMl,
                            texts.measure,
                          )
                          ? tide.barOnGoal
                          : tide.bar,
                      highlighted: day == selected,
                      onTap: () => onSelected(day),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        const SizedBox(height: 4),
        // The bars already name their days to screen readers.
        ExcludeSemantics(
          child: Row(
            children: [
              for (final day in history.days)
                Expanded(
                  child: week || day.day == 1 || day.day % 5 == 0
                      ? _AxisLabel(
                          week ? texts.weekdayLetter(day) : '${day.day}',
                          labels,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Numbers are wider than a day of the month, so they may overflow their slot.
class _AxisLabel extends StatelessWidget {
  const _AxisLabel(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 20,
    child: OverflowBox(
      minWidth: 0,
      maxWidth: 40,
      child: Text(
        text,
        style: style,
        textAlign: TextAlign.center,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.height,
    required this.color,
    required this.highlighted,
    required this.onTap,
  });

  final String label;
  final double height;
  final Color color;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    button: true,
    selected: highlighted,
    child: GestureDetector(
      // The whole column answers, as a short bar is hard to hit.
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: highlighted
              ? Theme.of(context).colorScheme.surfaceContainerHighest
              : null,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 1),
            constraints: const BoxConstraints(maxWidth: _maxBarWidth),
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _GoalLinePainter extends CustomPainter {
  _GoalLinePainter(this.position, this.color);

  /// From 0 at the baseline to 1 at the top.
  final double position;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final y = size.height * (1 - position);
    for (var x = 0.0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, y), Offset(min(x + 6, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(_GoalLinePainter oldDelegate) =>
      oldDelegate.position != position || oldDelegate.color != color;
}
