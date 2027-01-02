import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/achievements.dart';
import '../../../l10n/app_texts.dart';
import '../../core/confirm_dialog.dart';
import '../../core/messages.dart';
import '../../core/pressable.dart';
import '../view_models/achievements_view_model.dart';
import 'achievement_look.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.achievements)),
    body: SafeArea(
      child: switch (ref.watch(achievementsProvider)) {
        AsyncValue(:final value?) => _Content(value),
        AsyncError() => Center(child: Text(context.l10n.achievementsNotLoaded)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content(this.state);

  final AchievementsState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.l10n.challenges, style: text.titleLarge),
        const SizedBox(height: 4),
        Text(context.l10n.challengesHint),
        const SizedBox(height: 8),
        for (final challenge in Challenge.values)
          _ChallengeCard(challenge, state),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(context.l10n.achievements, style: text.titleLarge),
            ),
            Text(
              context.l10n.countOf(
                state.saved.earnedAt.length,
                Achievement.values.length,
              ),
              style: text.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            runSpacing: 20,
            children: [
              for (final achievement in Achievement.values)
                SizedBox(
                  // Rounded down, or the third one could not fit.
                  width: (constraints.maxWidth / 3).floorToDouble(),
                  child: _Medal(achievement, state),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _ChallengeCard extends ConsumerWidget {
  const _ChallengeCard(this.challenge, this.state);

  final Challenge challenge;
  final AchievementsState state;

  bool get _isActive => state.saved.active?.challenge == challenge;

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    if (state.saved.active != null &&
        !await confirm(
          context,
          title: context.l10n.askSwitchChallenge,
          action: context.l10n.switchChallenge,
        )) {
      return;
    }
    if (!context.mounted) return;
    await _save(
      context,
      () => ref.read(achievementsProvider.notifier).start(challenge),
    );
  }

  Future<void> _giveUp(BuildContext context, WidgetRef ref) async {
    if (await confirm(
          context,
          title: context.l10n.askGiveUp,
          action: context.l10n.giveUp,
        ) &&
        context.mounted) {
      await _save(context, ref.read(achievementsProvider.notifier).giveUp);
    }
  }

  Future<void> _save(
    BuildContext context,
    Future<bool> Function() change,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.saveFailed;
    if (!await change()) showMessage(messenger, failed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final timesDone = state.saved.timesDone[challenge] ?? 0;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(challenge.icon, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        challenge.title(context.l10n),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(challenge.description(context.l10n)),
                      if (timesDone > 0) ...[
                        const SizedBox(height: 4),
                        Text(
                          context.l10n.timesDone(timesDone),
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (_isActive) ...[
              const SizedBox(height: 16),
              _DayDots(done: state.activeDays, total: challenge.days),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _isActive
                  ? Pressable(
                      onPressed: () => _giveUp(context, ref),
                      builder: (onPressed) => TextButton(
                        onPressed: onPressed,
                        child: Text(context.l10n.giveUp),
                      ),
                    )
                  : Pressable(
                      onPressed: () => _start(context, ref),
                      builder: (onPressed) => FilledButton.tonal(
                        onPressed: onPressed,
                        child: Text(context.l10n.startChallenge),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One circle for each day of a challenge, filled once it is done.
class _DayDots extends StatelessWidget {
  const _DayDots({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var day = 0; day < total; day++)
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: day < done ? colors.secondaryContainer : null,
                  border: day < done
                      ? null
                      : Border.all(color: colors.outline, width: 1.5),
                ),
                child: day < done
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: colors.onSecondaryContainer,
                      )
                    : null,
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(context.l10n.daysOf(done, total)),
      ],
    );
  }
}

class _Medal extends StatelessWidget {
  const _Medal(this.achievement, this.state);

  final Achievement achievement;
  final AchievementsState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final earnedAt = state.saved.earnedAt[achievement];
    final earned = earnedAt != null;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: earned
                    ? colors.secondaryContainer
                    : colors.surfaceContainerHighest,
              ),
              child: Icon(
                earned ? achievement.icon : Icons.lock_outline,
                size: 32,
                semanticLabel: earned ? null : context.l10n.locked,
                color: earned
                    ? colors.onSecondaryContainer
                    : colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              achievement.title(context.l10n),
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(fontSize: 14),
            ),
            Text(
              earned
                  ? context.texts.fullDay(earnedAt)
                  : achievement.progress(state.record, context.texts),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
