import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/app_preferences.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../domain/volume.dart';
import '../../core/amount_dialog.dart';
import '../../core/messages.dart';
import '../../core/preferences_view_model.dart';
import '../../core/time_format.dart';
import '../../core/time_picker.dart';
import '../view_models/settings_view_model.dart';

String _formatInterval(int minutes) => switch ((minutes ~/ 60, minutes % 60)) {
  (0, final rest) => '$rest min',
  (final hours, 0) => '$hours h',
  (final hours, final rest) => '$hours h $rest',
};

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Configurações')),
    body: SafeArea(
      child: switch (ref.watch(settingsViewModelProvider)) {
        AsyncValue(:final value?) => _SettingsList(value),
        AsyncError() => const Center(
          child: Text('Não foi possível carregar as configurações'),
        ),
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
    Future<void> save(ReminderSettings next) async {
      final messenger = ScaffoldMessenger.of(context);
      final viewModel = ref.read(settingsViewModelProvider.notifier);
      switch (await viewModel.updateSettings(next)) {
        case SaveResult.saved:
          break;
        case SaveResult.invalid:
          showMessage(
            messenger,
            next.startMinutes >= next.endMinutes
                ? 'O início precisa ser antes do fim'
                : 'O resumo precisa ser depois do início',
          );
        case SaveResult.failed:
          showMessage(messenger, saveFailed);
      }
    }

    Future<void> changeTime(
      int current,
      ReminderSettings Function(int minutes) apply,
    ) async {
      final minutes = await showMinutesPicker(context, current);
      if (minutes != null) await save(apply(minutes));
    }

    return ListView(
      children: [
        _SettingTile(
          title: 'Meta diária',
          value: formatVolume(settings.dailyGoalMl),
          onTap: () async {
            final goal = await showAmountDialog(
              context,
              title: 'Meta diária',
              initialMl: settings.dailyGoalMl,
            );
            if (goal == null) return;
            await save(settings.copyWith(dailyGoalMl: goal));
          },
        ),
        SwitchListTile(
          title: const Text('Lembretes'),
          value: settings.enabled,
          onChanged: (enabled) => save(settings.copyWith(enabled: enabled)),
        ),
        _SettingTile(
          title: 'Início',
          value: formatMinutes(settings.startMinutes),
          enabled: settings.enabled,
          onTap: () => changeTime(
            settings.startMinutes,
            (minutes) => settings.copyWith(startMinutes: minutes),
          ),
        ),
        _SettingTile(
          title: 'Fim',
          value: formatMinutes(settings.endMinutes),
          enabled: settings.enabled,
          onTap: () => changeTime(
            settings.endMinutes,
            (minutes) => settings.copyWith(endMinutes: minutes),
          ),
        ),
        _SettingTile(
          title: 'Intervalo',
          value: _formatInterval(settings.intervalMinutes),
          enabled: settings.enabled,
          onTap: () async {
            final interval = await _pickInterval(context);
            if (interval == null) return;
            await save(settings.copyWith(intervalMinutes: interval));
          },
        ),
        SwitchListTile(
          title: const Text('Pular se acabou de beber'),
          subtitle: const Text('Sem lembrete logo depois de um registro'),
          value: settings.skipAfterDrink,
          onChanged: settings.enabled
              ? (skip) => save(settings.copyWith(skipAfterDrink: skip))
              : null,
        ),
        SwitchListTile(
          title: const Text('Parar ao bater a meta'),
          subtitle: const Text('Sem mais lembretes naquele dia'),
          value: settings.stopAtGoal,
          onChanged: settings.enabled
              ? (stop) => save(settings.copyWith(stopAtGoal: stop))
              : null,
        ),
        _SettingTile(
          title: 'Quantidade padrão',
          subtitle: 'Usada no botão "Bebi" da notificação',
          value: formatVolume(settings.defaultAmountMl),
          onTap: () async {
            final amount = await showAmountDialog(
              context,
              initialMl: settings.defaultAmountMl,
            );
            if (amount == null) return;
            await save(settings.copyWith(defaultAmountMl: amount));
          },
        ),
        _SettingTile(
          title: 'Resumo do dia',
          value: formatMinutes(settings.summaryMinutes),
          onTap: () => changeTime(
            settings.summaryMinutes,
            (minutes) => settings.copyWith(summaryMinutes: minutes),
          ),
        ),
        const _QuickAmountsTile(),
        const _ThemeTile(),
        ListTile(
          title: const Text('Os lembretes não chegam?'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/help'),
        ),
      ],
    );
  }
}

Future<int?> _pickInterval(BuildContext context) => showDialog<int>(
  context: context,
  builder: (context) => SimpleDialog(
    title: const Text('Avisar a cada'),
    children: [
      for (final interval in allowedIntervals)
        SimpleDialogOption(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          onPressed: () => Navigator.of(context).pop(interval),
          child: Text(_formatInterval(interval)),
        ),
    ],
  ),
);

Future<void> _savePreferences(
  BuildContext context,
  WidgetRef ref,
  AppPreferences next,
) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!await ref.read(preferencesProvider.notifier).save(next)) {
    showMessage(messenger, saveFailed);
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
      title: const Text('Botões de quantidade'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          spacing: 8,
          children: [
            for (final amount in amounts)
              InputChip(
                label: Text(formatVolume(amount)),
                deleteButtonTooltipMessage: 'Remover ${formatVolume(amount)}',
                onDeleted: amounts.length == 1
                    ? null
                    : () => save(amounts.where((other) => other != amount)),
              ),
            if (amounts.length < maxQuickAmounts)
              ActionChip(
                avatar: const Icon(Icons.add),
                label: const Text('Adicionar'),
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

class _ThemeTile extends ConsumerWidget {
  const _ThemeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider).value;
    if (preferences == null) return const SizedBox.shrink();
    return ListTile(
      title: const Text('Aparência'),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SegmentedButton<AppTheme>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: AppTheme.system, label: Text('Celular')),
            ButtonSegment(value: AppTheme.light, label: Text('Claro')),
            ButtonSegment(value: AppTheme.dark, label: Text('Escuro')),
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

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.title,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.enabled = true,
  });

  final String title;
  final String value;
  final String? subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    enabled: enabled,
    onTap: onTap,
  );
}
