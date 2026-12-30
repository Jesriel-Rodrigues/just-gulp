import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/providers.dart';
import '../../domain/models/reminder_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/app_texts.dart';
import '../core/messages.dart';
import '../core/permission_banner.dart';
import '../core/preferences_view_model.dart';
import '../core/pressable.dart';
import '../settings/view_models/settings_view_model.dart';
import '../settings/widgets/setting_tiles.dart';
import '../today/widgets/tide_background.dart';

List<({String title, String text})> _stepsIn(
  AppLocalizations l10n,
  String suggestedGoal,
) => [
  (title: l10n.welcomeGoal, text: l10n.welcomeGoalText(suggestedGoal)),
  (title: l10n.welcomeTime, text: l10n.welcomeTimeText),
  (title: l10n.welcomeNotices, text: l10n.welcomeNoticesText),
];

/// Shown once, before anything else. The water rises with every step.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  var _step = 0;

  static const _stepCount = 3;

  bool get _last => _step == _stepCount - 1;

  Future<void> _finish({required bool askPermission}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    if (askPermission) {
      await ref.read(notificationServiceProvider).requestNotifications();
      ref.invalidate(permissionStateProvider);
    }
    final preferences = await ref.read(preferencesProvider.future);
    final saved = await ref
        .read(preferencesProvider.notifier)
        .save(preferences.copyWith(welcomeDone: true));
    if (!saved) showMessage(messenger, l10n.saveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final settings =
        ref.watch(settingsViewModelProvider).value ?? const ReminderSettings();
    final step = _stepsIn(context.l10n, context.texts.suggestedGoal)[_step];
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
                      child: Text(
                        _last
                            ? context.l10n.allowNotices
                            : context.l10n.continueButton,
                      ),
                    ),
                  ),
                  if (_last)
                    TextButton(
                      onPressed: () => _finish(askPermission: false),
                      child: Text(context.l10n.notNow),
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
