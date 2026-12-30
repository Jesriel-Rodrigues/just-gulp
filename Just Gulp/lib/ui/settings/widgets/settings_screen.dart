import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/providers.dart';
import '../../../data/services/health_service.dart';
import '../../../domain/models/app_preferences.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../l10n/app_texts.dart';
import '../../core/amount_dialog.dart';
import '../../core/messages.dart';
import '../../core/preferences_view_model.dart';
import '../../core/time_format.dart';
import '../view_models/settings_view_model.dart';
import 'setting_tiles.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.settings)),
    body: SafeArea(
      child: switch (ref.watch(settingsViewModelProvider)) {
        AsyncValue(:final value?) => _SettingsList(value),
        AsyncError() => Center(child: Text(context.l10n.settingsNotLoaded)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    ),
  );
}

class _SettingsList extends ConsumerWidget {
  const _SettingsList(this.settings);

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> save(ReminderSettings next) =>
        saveSettings(context, ref, next);

    return ListView(
      children: [
        GoalTile(settings),
        SwitchListTile(
          title: Text(context.l10n.reminders),
          value: settings.enabled,
          onChanged: (enabled) => save(settings.copyWith(enabled: enabled)),
        ),
        ReminderTimeTiles(settings),
        SwitchListTile(
          title: Text(context.l10n.skipAfterDrink),
          subtitle: Text(context.l10n.skipAfterDrinkHint),
          value: settings.skipAfterDrink,
          onChanged: settings.enabled
              ? (skip) => save(settings.copyWith(skipAfterDrink: skip))
              : null,
        ),
        SwitchListTile(
          title: Text(context.l10n.stopAtGoal),
          subtitle: Text(context.l10n.stopAtGoalHint),
          value: settings.stopAtGoal,
          onChanged: settings.enabled
              ? (stop) => save(settings.copyWith(stopAtGoal: stop))
              : null,
        ),
        DefaultAmountTile(settings),
        SettingTile(
          title: context.l10n.dailySummary,
          value: formatMinutes(settings.summaryMinutes),
          onTap: () => changeTime(
            context,
            ref,
            settings.summaryMinutes,
            (minutes) => settings.copyWith(summaryMinutes: minutes),
          ),
        ),
        const _QuickAmountsTile(),
        const _ThemeTile(),
        const _HealthTile(),
        ListTile(
          title: Text(context.l10n.noReminders),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/help'),
        ),
      ],
    );
  }
}

Future<void> _savePreferences(
  BuildContext context,
  WidgetRef ref,
  AppPreferences next,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  if (!await ref.read(preferencesProvider.notifier).save(next)) {
    showMessage(messenger, l10n.saveFailed);
  }
}

class _QuickAmountsTile extends ConsumerWidget {
  const _QuickAmountsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();
    final amounts = preferences.quickAmounts;

    Future<void> save(Iterable<int> next) => _savePreferences(
      context,
      ref,
      preferences.copyWith(quickAmounts: {...next}.toList()..sort()),
    );

    return ListTile(
      title: Text(context.l10n.quickAmounts),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 8,
          children: [
            for (final amount in amounts)
              InputChip(
                label: Text(context.texts.volume(amount)),
                deleteButtonTooltipMessage: context.l10n.removeAmount(
                  context.texts.volume(amount),
                ),
                onDeleted: amounts.length == 1
                    ? null
                    : () => save(amounts.where((other) => other != amount)),
              ),
            if (amounts.length < maxQuickAmounts)
              ActionChip(
                avatar: const Icon(Icons.add),
                label: Text(context.l10n.add),
                onPressed: () async {
                  final amount = await showAmountDialog(context);
                  if (amount != null && context.mounted) {
                    await save([...amounts, amount]);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Off as well when the permission was taken away in the phone settings.
final healthConnectedProvider = FutureProvider.autoDispose<bool>(
  (ref) async =>
      (await ref.watch(preferencesProvider.future)).healthConnect &&
      await ref.watch(healthServiceProvider).isAllowed(),
);

class _HealthTile extends ConsumerWidget {
  const _HealthTile();

  Future<void> _change(BuildContext context, WidgetRef ref, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final health = ref.read(healthServiceProvider);
    if (on) {
      switch (await health.connect()) {
        case HealthAccess.granted:
          break;
        case HealthAccess.denied:
          return showMessage(messenger, l10n.healthDenied);
        case HealthAccess.notInstalled:
          await health.openStore();
          return showMessage(messenger, l10n.healthNotInstalled);
        case HealthAccess.unavailable:
          return showMessage(messenger, l10n.healthUnavailable);
      }
    }
    if (!context.mounted) return;
    final preferences = await ref.read(preferencesProvider.future);
    if (!context.mounted) return;
    await _savePreferences(
      context,
      ref,
      preferences.copyWith(healthConnect: on),
    );
    if (context.mounted) ref.invalidate(healthConnectedProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    title: const Text('Health Connect'),
    subtitle: Text(context.l10n.healthHint),
    value: ref.watch(healthConnectedProvider).value ?? false,
    onChanged: (on) => _change(context, ref, on),
  );
}

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();
    return ListTile(
      title: Text(context.l10n.look),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<AppTheme>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: AppTheme.system,
              label: Text(context.l10n.fromPhone),
            ),
            ButtonSegment(
              value: AppTheme.light,
              label: Text(context.l10n.lightLook),
            ),
            ButtonSegment(
              value: AppTheme.dark,
              label: Text(context.l10n.darkLook),
            ),
          ],
          selected: {preferences.theme},
          onSelectionChanged: (selection) => _savePreferences(
            context,
            ref,
            preferences.copyWith(theme: selection.single),
          ),
        ),
      ),
    );
  }
}
