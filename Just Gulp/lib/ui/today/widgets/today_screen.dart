import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/providers.dart';
import '../../../domain/goal.dart';
import '../../../domain/models/drink_entry.dart';
import '../../../domain/reminder_schedule.dart';
import '../../../l10n/app_texts.dart';
import '../../core/amount_dialog.dart';
import '../../core/confirm_dialog.dart';
import '../../core/drink_kind.dart';
import '../../core/messages.dart';
import '../../core/permission_banner.dart';
import '../../core/preferences_view_model.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../../core/time_format.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/streak_provider.dart';
import '../view_models/today_view_model.dart';
import 'counting_volume.dart';
import 'droplet.dart';
import 'tide_background.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayViewModelProvider);
    final goalMl = ref.watch(settingsViewModelProvider).value?.dailyGoalMl;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(context.l10n.today),
        actions: [
          const _PauseButton(),
          IconButton(
            tooltip: context.l10n.achievements,
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => context.push('/achievements'),
          ),
          IconButton(
            tooltip: context.l10n.history,
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            tooltip: context.l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: TideBackground(
              progress: goalMl == null
                  ? 0
                  : goalProgress(today.value?.totalMl ?? 0, goalMl),
            ),
          ),
          SafeArea(
            child: switch (today) {
              AsyncValue(:final value?) => _TodayContent(value, goalMl),
              AsyncError() => Center(child: Text(context.l10n.drinksNotLoaded)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _TodayContent extends ConsumerWidget {
  const _TodayContent(this.today, this.goalMl);

  final TodayState today;
  final int? goalMl;

  Future<void> _addQuick(
    BuildContext context,
    WidgetRef ref,
    int amount,
  ) async {
    if (await confirmAmount(context, amount) && context.mounted) {
      await _add(context, ref, amount);
    }
  }

  Future<void> _addOther(BuildContext context, WidgetRef ref) async {
    final drink = await showDrinkDialog(context, ref.read(clockProvider));
    if (drink != null && context.mounted) {
      await _add(context, ref, drink.amountMl, at: drink.at, kind: drink.kind);
    }
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    int amount, {
    DateTime? at,
    DrinkKind kind = DrinkKind.water,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final texts = context.texts;
    final viewModel = ref.read(todayViewModelProvider.notifier);
    switch (await viewModel.add(amount, at: at, kind: kind)) {
      case ChangeResult.done:
        // Otherwise nothing on this screen would show that it was saved.
        if (at != null && at.day != ref.read(clockProvider)().day) {
          showMessage(
            messenger,
            texts.l10n.loggedYesterday(texts.volume(amount), formatTime(at)),
          );
        }
      case ChangeResult.noticesFailed:
        showMessage(messenger, texts.l10n.noticesFailed);
      case ChangeResult.failed:
        showMessage(messenger, texts.l10n.saveFailed);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DrinkEntry entry,
  ) async {
    final viewModel = ref.read(todayViewModelProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final texts = context.texts;
    void offerUndo() => showMessage(
      messenger,
      texts.l10n.deleted(texts.volume(entry.amountMl)),
      action: SnackBarAction(
        label: texts.l10n.undo,
        onPressed: () async {
          if (await viewModel.restore(entry) == ChangeResult.failed) {
            showMessage(messenger, texts.l10n.saveFailed);
          }
        },
      ),
    );
    if (await viewModel.delete(entry, onSaved: offerUndo) ==
        ChangeResult.failed) {
      showMessage(messenger, texts.l10n.deleteFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final goalMl = this.goalMl;
    final quickAmounts =
        ref.watch(preferencesProvider).value?.quickAmounts ??
        context.texts.starterQuickAmounts;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const PermissionBanner(),
        if (ref.watch(_pausedProvider)) const _PausedNote(),
        Padding(
          // Room for the droplet to jump.
          padding: const EdgeInsets.only(top: 24, bottom: 32),
          child: Column(
            key: const Key('today-total'),
            children: [
              SizedBox.fromSize(
                size: Droplet.size,
                child: goalMl == null
                    ? null
                    : Droplet(totalMl: today.totalMl, goalMl: goalMl),
              ),
              const SizedBox(height: 8),
              FittedBox(
                child: CountingVolume(
                  today.totalMl,
                  style: theme.textTheme.displayLarge?.copyWith(fontSize: 76),
                ),
              ),
              if (goalMl != null) ...[
                Text(
                  context.l10n.ofGoal(context.texts.volume(goalMl)),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  context.texts.goalLabel(today.totalMl, goalMl),
                  style: theme.textTheme.bodyLarge,
                ),
                if (ref.watch(streakProvider).value case final streak?
                    when streak > 1) ...[
                  const SizedBox(height: 12),
                  _StreakBadge(streak),
                ],
              ],
            ],
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final amount in quickAmounts)
              Pressable(
                onPressed: () => _addQuick(context, ref, amount),
                builder: (onPressed) => FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(96, 48),
                  ),
                  onPressed: onPressed,
                  child: Text(context.texts.volume(amount)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: Pressable(
            onPressed: () => _addOther(context, ref),
            builder: (onPressed) => OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(96, 48)),
              onPressed: onPressed,
              child: Text(context.l10n.otherAmount),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (today.entries.isEmpty)
          Center(child: Text(context.l10n.noDrinksToday))
        else
          _GlassCard(
            child: Column(
              children: [
                for (final entry in today.entries)
                  _EntryTile(
                    entry,
                    onDelete: () => _delete(context, ref, entry),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

final _pausedProvider = Provider.autoDispose<bool>((ref) {
  // Checked again when the app comes back, as the day may have changed.
  ref.watch(todayViewModelProvider);
  final settings = ref.watch(settingsViewModelProvider).value;
  return settings != null &&
      settings.enabled &&
      settings.isPausedAt(ref.read(clockProvider)());
});

class _PauseButton extends ConsumerWidget {
  const _PauseButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsViewModelProvider).value;
    if (settings == null || !settings.enabled) return const SizedBox.shrink();
    final paused = ref.watch(_pausedProvider);

    Future<void> save(DateTime? pausedUntil) async {
      final messenger = ScaffoldMessenger.of(context);
      final texts = context.texts;
      final result = await ref
          .read(settingsViewModelProvider.notifier)
          .updateSettings(settings.copyWith(pausedUntil: pausedUntil));
      switch (result) {
        case SaveResult.saved:
          break;
        case SaveResult.noticesFailed:
          showMessage(messenger, texts.l10n.settingNoticesFailed);
        case SaveResult.invalid || SaveResult.failed:
          showMessage(messenger, texts.l10n.saveFailed);
      }
    }

    return IconButton(
      tooltip: paused
          ? context.l10n.resumeReminders
          : context.l10n.pauseReminders,
      icon: Icon(
        paused ? Icons.notifications_paused : Icons.notifications_outlined,
      ),
      onPressed: () async {
        if (paused) {
          await save(null);
        } else if (await confirm(
              context,
              title: context.l10n.askPause,
              action: context.l10n.pause,
            ) &&
            context.mounted) {
          await save(atMinutes(ref.read(clockProvider)(), 0, addDays: 1));
        }
      },
    );
  }
}

class _PausedNote extends StatelessWidget {
  const _PausedNote();

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.notifications_paused),
      title: Text(context.l10n.remindersPaused),
    ),
  );
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge(this.days);

  final int days;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: colors.surfaceContainerLow,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.local_fire_department, size: 20),
            const SizedBox(width: 6),
            Flexible(child: Text(context.l10n.streak(days))),
          ],
        ),
      ),
    );
  }
}

/// Lets the water rising behind it show through.
class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tide = theme.extension<TideColors>()!;
    // The softer color of these is hard to read over the water.
    final ink = theme.colorScheme.onSurface;
    return Card(
      color: tide.glass,
      // A shadow would show through.
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: tide.glassEdge),
      ),
      child: ListTileTheme.merge(
        iconColor: ink,
        subtitleTextStyle: theme.textTheme.bodyMedium?.copyWith(color: ink),
        child: IconButtonTheme(
          data: IconButtonThemeData(
            style: IconButton.styleFrom(foregroundColor: ink),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile(this.entry, {required this.onDelete});

  final DrinkEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: DrinkBadge(entry.kind),
    title: Text(context.texts.volume(entry.amountMl)),
    subtitle: Text(
      entry.kind == DrinkKind.water
          ? formatTime(entry.createdAt)
          : '${entry.kind.label(context.l10n)}, ${formatTime(entry.createdAt)}',
    ),
    trailing: Pressable(
      onPressed: onDelete,
      builder: (onPressed) => IconButton(
        tooltip: context.l10n.deleteDrink,
        icon: const Icon(Icons.close),
        onPressed: onPressed,
      ),
    ),
  );
}
