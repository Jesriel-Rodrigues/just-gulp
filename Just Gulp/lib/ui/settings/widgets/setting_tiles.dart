import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/reminder_settings.dart';
import '../../../domain/volume.dart';
import '../../core/amount_dialog.dart';
import '../../core/messages.dart';
import '../../core/time_format.dart';
import '../../core/time_picker.dart';
import '../view_models/settings_view_model.dart';

/// Saves [next], explaining on screen why when that is not possible.
Future<void> saveSettings(
  BuildContext context,
  WidgetRef ref,
  ReminderSettings next,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final viewModel = ref.read(settingsViewModelProvider.notifier);
  switch (await viewModel.updateSettings(next)) {
    case SaveResult.saved:
      break;
    case SaveResult.noticesFailed:
      showMessage(messenger, settingNoticesFailed);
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
  BuildContext context,
  WidgetRef ref,
  int current,
  ReminderSettings Function(int minutes) apply,
) async {
  final minutes = await showMinutesPicker(context, current);
  if (minutes != null && context.mounted) {
    await saveSettings(context, ref, apply(minutes));
  }
}

class GoalTile extends ConsumerWidget {
  const GoalTile(this.settings, {super.key});

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingTile(
    title: 'Meta diária',
    value: formatVolume(settings.dailyGoalMl),
    onTap: () async {
      final goal = await showAmountDialog(
        context,
        title: 'Meta diária',
        initialMl: settings.dailyGoalMl,
      );
      if (goal == null || !context.mounted) return;
      await saveSettings(context, ref, settings.copyWith(dailyGoalMl: goal));
    },
  );
}

class DefaultAmountTile extends ConsumerWidget {
  const DefaultAmountTile(this.settings, {super.key});

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingTile(
    title: 'Quantidade padrão',
    subtitle: 'Usada no botão "Bebi" da notificação',
    value: formatVolume(settings.defaultAmountMl),
    onTap: () async {
      final amount = await showAmountDialog(
        context,
        initialMl: settings.defaultAmountMl,
      );
      if (amount == null || !context.mounted) return;
      await saveSettings(
        context,
        ref,
        settings.copyWith(defaultAmountMl: amount),
      );
    },
  );
}

/// Start, end and interval of the reminders.
class ReminderTimeTiles extends ConsumerWidget {
  const ReminderTimeTiles(this.settings, {super.key});

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      SettingTile(
        title: 'Início',
        value: formatMinutes(settings.startMinutes),
        enabled: settings.enabled,
        onTap: () => changeTime(
          context,
          ref,
          settings.startMinutes,
          (minutes) => settings.copyWith(startMinutes: minutes),
        ),
      ),
      SettingTile(
        title: 'Fim',
        value: formatMinutes(settings.endMinutes),
        enabled: settings.enabled,
        onTap: () => changeTime(
          context,
          ref,
          settings.endMinutes,
          (minutes) => settings.copyWith(endMinutes: minutes),
        ),
      ),
      SettingTile(
        title: 'Intervalo',
        value: _formatInterval(settings.intervalMinutes),
        enabled: settings.enabled,
        onTap: () async {
          final interval = await _pickInterval(context);
          if (interval == null || !context.mounted) return;
          await saveSettings(
            context,
            ref,
            settings.copyWith(intervalMinutes: interval),
          );
        },
      ),
    ],
  );
}

String _formatInterval(int minutes) => switch ((minutes ~/ 60, minutes % 60)) {
  (0, final rest) => '$rest min',
  (final hours, 0) => '$hours h',
  (final hours, final rest) => '$hours h $rest',
};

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

class SettingTile extends StatelessWidget {
  const SettingTile({
    super.key,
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
