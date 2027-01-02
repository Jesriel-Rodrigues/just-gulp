import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/reminder_settings.dart';
import '../../../l10n/app_texts.dart';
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
  final l10n = context.l10n;
  final viewModel = ref.read(settingsViewModelProvider.notifier);
  switch (await viewModel.updateSettings(next)) {
    case SaveResult.saved:
      break;
    case SaveResult.noticesFailed:
      showMessage(messenger, l10n.settingNoticesFailed);
    case SaveResult.invalid:
      showMessage(
        messenger,
        next.startMinutes >= next.endMinutes
            ? l10n.startAfterEnd
            : l10n.summaryBeforeStart,
      );
    case SaveResult.failed:
      showMessage(messenger, l10n.saveFailed);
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
    icon: Icons.flag_outlined,
    title: context.l10n.dailyGoal,
    value: context.texts.volume(settings.dailyGoalMl),
    onTap: () async {
      final goal = await showAmountDialog(
        context,
        title: context.l10n.dailyGoal,
        initialMl: settings.dailyGoalMl,
      );
      if (goal == null || !context.mounted) return;
      await saveSettings(context, ref, settings.withDailyGoal(goal));
    },
  );
}

class DefaultAmountTile extends ConsumerWidget {
  const DefaultAmountTile(this.settings, {super.key});

  final ReminderSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingTile(
    icon: Icons.local_drink_outlined,
    title: context.l10n.defaultAmount,
    subtitle: context.l10n.defaultAmountHint,
    value: context.texts.volume(settings.defaultAmountMl),
    onTap: () async {
      final amount = await showAmountDialog(
        context,
        initialMl: settings.defaultAmountMl,
      );
      if (amount == null || !context.mounted) return;
      await saveSettings(context, ref, settings.withDefaultAmount(amount));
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
        icon: Icons.wb_sunny_outlined,
        title: context.l10n.start,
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
        icon: Icons.bedtime_outlined,
        title: context.l10n.end,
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
        icon: Icons.timer_outlined,
        title: context.l10n.interval,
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
    title: Text(context.l10n.remindEvery),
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
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? subtitle;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: Text(value, style: Theme.of(context).textTheme.bodyLarge),
    enabled: enabled,
    onTap: onTap,
  );
}

/// A few settings about the same thing, in a card under their name.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          // Or the ripple of the first and last ones would pass the corners.
          clipBehavior: Clip.antiAlias,
          child: ListTileTheme.merge(
            // The icons leave less room for large text.
            horizontalTitleGap: 8,
            child: Column(children: children),
          ),
        ),
      ],
    ),
  );
}

/// A setting whose [child] needs the whole width, under its name.
class WideSettingTile extends StatelessWidget {
  const WideSettingTile({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ListTile(leading: Icon(icon), title: Text(title)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ],
  );
}
