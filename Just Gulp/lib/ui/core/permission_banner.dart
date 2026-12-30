import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/providers.dart';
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
        title: 'As notificações estão desligadas',
        message: 'Sem elas, os lembretes e o resumo do dia não aparecem.',
        action: 'Abrir configurações',
        onPressed: service.openNotificationSettings,
      ),
      PermissionState(exactAlarms: false) => _Banner(
        title: 'Os lembretes podem atrasar',
        message: 'Permita "Alarmes e lembretes" para receber na hora certa.',
        action: 'Permitir',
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
