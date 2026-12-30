import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/providers.dart';
import '../../../domain/goal.dart';
import '../../../domain/models/app_preferences.dart';
import '../../../domain/models/drink_entry.dart';
import '../../../domain/volume.dart';
import '../../core/amount_dialog.dart';
import '../../core/confirm_amount_dialog.dart';
import '../../core/messages.dart';
import '../../core/permission_banner.dart';
import '../../core/preferences_view_model.dart';
import '../../core/pressable.dart';
import '../../core/time_format.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../view_models/streak_provider.dart';
import '../view_models/today_view_model.dart';
import 'counting_volume.dart';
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
        title: const Text('Hoje'),
        actions: [
          IconButton(
            tooltip: 'Histórico',
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            tooltip: 'Configurações',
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
              AsyncError() => const Center(
                child: Text('Não foi possível carregar os registros'),
              ),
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
    final now = ref.read(clockProvider)();
    final drink = await showDrinkDialog(context, now);
    if (drink != null && context.mounted) {
      await _add(context, ref, drink.amountMl, at: drink.at);
    }
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    int amount, {
    DateTime? at,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final viewModel = ref.read(todayViewModelProvider.notifier);
    switch (await viewModel.add(amount, at: at)) {
      case ChangeResult.done:
        // Otherwise nothing on this screen would show that it was saved.
        if (at != null && at.day != ref.read(clockProvider)().day) {
          showMessage(
            messenger,
            '${formatVolume(amount)} registrados ontem, às ${formatTime(at)}',
          );
        }
      case ChangeResult.noticesFailed:
        showMessage(
          messenger,
          'Água registrada, mas os avisos não foram atualizados.',
        );
      case ChangeResult.failed:
        showMessage(messenger, saveFailed);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DrinkEntry entry,
  ) async {
    final viewModel = ref.read(todayViewModelProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    if (await viewModel.delete(entry.id) == ChangeResult.failed) {
      showMessage(messenger, deleteFailed);
      return;
    }
    showMessage(
      messenger,
      '${formatVolume(entry.amountMl)} apagados',
      action: SnackBarAction(
        label: 'Desfazer',
        onPressed: () async {
          if (await viewModel.restore(entry) == ChangeResult.failed) {
            showMessage(messenger, saveFailed);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final goalMl = this.goalMl;
    final preferences =
        ref.watch(preferencesProvider).value ?? const AppPreferences();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const PermissionBanner(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            key: const Key('today-total'),
            children: [
              FittedBox(
                child: CountingVolume(
                  today.totalMl,
                  style: theme.textTheme.displayLarge?.copyWith(fontSize: 76),
                ),
              ),
              if (goalMl != null) ...[
                Text(
                  'de ${formatVolume(goalMl)}',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  goalLabel(today.totalMl, goalMl),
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
            for (final amount in preferences.quickAmounts)
              Pressable(
                onPressed: () => _addQuick(context, ref, amount),
                builder: (onPressed) => FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(96, 48),
                  ),
                  onPressed: onPressed,
                  child: Text(formatVolume(amount)),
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
              child: const Text('Outra quantidade'),
            ),
          ),
        ),
        const SizedBox(height: 24),
        if (today.entries.isEmpty)
          const Center(child: Text('Nenhum registro hoje'))
        else
          Card(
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
            Flexible(child: Text('$days dias seguidos na meta')),
          ],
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
    leading: const Icon(Icons.water_drop_outlined),
    title: Text(formatVolume(entry.amountMl)),
    subtitle: Text(formatTime(entry.createdAt)),
    trailing: Pressable(
      onPressed: onDelete,
      builder: (onPressed) => IconButton(
        tooltip: 'Apagar registro',
        icon: const Icon(Icons.close),
        onPressed: onPressed,
      ),
    ),
  );
}
