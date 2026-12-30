import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/providers.dart';
import '../../l10n/app_texts.dart';
import 'pressable.dart';

class PermissionState {
  const PermissionState({
    required this.notifications,
    required this.exactAlarms,
  });

  final bool notifications;
  final bool exactAlarms;
}

final permissionStateProvider = FutureProvider<PermissionState>((ref) async {
  final service = ref.watch(notificationServiceProvider);
  return PermissionState(
    notifications: await service.notificationsAllowed(),
    exactAlarms: await service.exactAlarmsAllowed(),
  );
});

/// Shows the most important missing permission, or nothing.
class PermissionBanner extends ConsumerWidget {
  const PermissionBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissions = ref.watch(permissionStateProvider).value;
    final service = ref.watch(notificationServiceProvider);
    return switch (permissions) {
      PermissionState(notifications: false) => _Banner(
        title: context.l10n.notificationsOff,
        message: context.l10n.notificationsOffHint,
        action: context.l10n.openSettings,
        onPressed: service.openNotificationSettings,
      ),
      PermissionState(exactAlarms: false) => _Banner(
        title: context.l10n.remindersMayBeLate,
        message: context.l10n.remindersMayBeLateHint,
        action: context.l10n.allow,
        onPressed: service.requestExactAlarms,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.title,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(message),
          Align(
            alignment: Alignment.centerRight,
            child: Pressable(
              onPressed: onPressed,
              builder: (onPressed) =>
                  TextButton(onPressed: onPressed, child: Text(action)),
            ),
          ),
        ],
      ),
    ),
  );
}
