import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/providers.dart';
import '../../domain/models/reminder_settings.dart';
import '../core/messages.dart';
import '../core/permission_banner.dart';
import '../core/preferences_view_model.dart';
import '../core/pressable.dart';
import '../settings/view_models/settings_view_model.dart';
import '../settings/widgets/setting_tiles.dart';
import '../today/widgets/tide_background.dart';

const _steps = [
  (
    title: 'Quanto você quer beber?',
    text:
        'Sugerimos 2 litros por dia. Se um profissional de saúde indicou '
        'outro valor, use o dele.',
  ),
  (
    title: 'Quando posso avisar?',
    text: 'Os lembretes chegam dentro desse horário, todos os dias.',
  ),
  (
    title: 'Posso mandar avisos?',
    text:
        'É assim que os lembretes e o resumo do dia chegam até você. Dá '
        'para registrar a água direto no aviso, sem abrir o app.',
  ),
];

/// Shown once, before anything else. The water rises with every step.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  var _step = 0;

  bool get _last => _step == _steps.length - 1;

  Future<void> _finish({required bool askPermission}) async {
    final messenger = ScaffoldMessenger.of(context);
    if (askPermission) {
      await ref.read(notificationServiceProvider).requestNotifications();
      ref.invalidate(permissionStateProvider);
    }
    final preferences = await ref.read(preferencesProvider.future);
    final saved = await ref
        .read(preferencesProvider.notifier)
        .save(preferences.copyWith(welcomeDone: true));
    if (!saved) showMessage(messenger, saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final settings =
        ref.watch(settingsViewModelProvider).value ?? const ReminderSettings();
    final step = _steps[_step];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: TideBackground(progress: 0.1 + 0.22 * _step),
            ),
            SafeArea(
              child: ListView(
                // Every step starts at its top.
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
                children: [
                  Text(
                    step.title,
                    style: text.headlineMedium?.copyWith(fontSize: 34),
                  ),
                  const SizedBox(height: 12),
                  Text(step.text, style: text.bodyLarge),
                  const SizedBox(height: 24),
                  if (!_last)
                    Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: _step == 0
                          ? Column(
                              children: [
                                GoalTile(settings),
                                DefaultAmountTile(settings),
                              ],
                            )
                          : ReminderTimeTiles(settings),
                    ),
                  const SizedBox(height: 24),
                  Pressable(
                    onPressed: _last
                        ? () => _finish(askPermission: true)
                        : () => setState(() => _step++),
                    builder: (onPressed) => FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: onPressed,
                      child: Text(_last ? 'Permitir avisos' : 'Continuar'),
                    ),
                  ),
                  if (_last)
                    TextButton(
                      onPressed: () => _finish(askPermission: false),
                      child: const Text('Agora não'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
