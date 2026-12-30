import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'config/providers.dart';
import 'domain/models/app_preferences.dart';
import 'l10n/app_localizations.dart';
import 'l10n/app_texts.dart';
import 'notifications/reminder_sync.dart';
import 'routing/router.dart';
import 'ui/core/messages.dart';
import 'ui/core/permission_banner.dart';
import 'ui/core/preferences_view_model.dart';
import 'ui/core/report_failure.dart';
import 'ui/core/theme.dart';
import 'ui/settings/view_models/settings_view_model.dart';
import 'ui/settings/widgets/settings_screen.dart';
import 'ui/today/view_models/today_view_model.dart';

class JustGulpApp extends ConsumerStatefulWidget {
  const JustGulpApp({super.key});

  @override
  ConsumerState<JustGulpApp> createState() => _JustGulpAppState();
}

class _JustGulpAppState extends ConsumerState<JustGulpApp> {
  final _router = createRouter();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refresh()));
    ref.listenManual(
      settingsViewModelProvider.select((s) => s.value?.defaultAmountMl),
      (_, amount) => unawaited(_updateShortcut(amount)),
      fireImmediately: true,
    );
    unawaited(_start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  Future<void> _updateShortcut(int? amountMl) async {
    if (amountMl == null) return;
    final texts = ref.read(textsProvider);
    try {
      await ref
          .read(shortcutServiceProvider)
          .showDrink(amountMl, texts.l10n.drank(texts.volume(amountMl)));
    } catch (error, stack) {
      reportFailure(error, stack);
    }
  }

  Future<void> _addFromShortcut(int amountMl) async {
    _router.go('/');
    void show(String text) {
      if (_messenger.currentState case final messenger?) {
        showMessage(messenger, text);
      }
    }

    final texts = ref.read(textsProvider);
    final result = await ref
        .read(todayViewModelProvider.notifier)
        .add(
          amountMl,
          onSaved: () => show(texts.l10n.logged(texts.volume(amountMl))),
        );
    if (result == ChangeResult.noticesFailed) show(texts.l10n.noticesFailed);
    if (result == ChangeResult.failed) show(texts.l10n.saveFailed);
  }

  Future<void> _start() async {
    unawaited(ref.read(shortcutServiceProvider).init(_addFromShortcut));
    unawaited(ref.read(homeWidgetServiceProvider).init());
    final notifications = ref.read(notificationServiceProvider);
    await ref.read(reminderSyncProvider).syncAll();
    // On the first opening, the welcome steps explain it before asking.
    final preferences = await ref.read(preferencesRepositoryProvider).load();
    if (preferences.welcomeDone &&
        !await notifications.notificationsAllowed()) {
      await notifications.requestNotifications();
      if (mounted) ref.invalidate(permissionStateProvider);
    }
  }

  /// The day, the permissions or the drinks may have changed while away.
  Future<void> _refresh() async {
    ref
      ..invalidate(permissionStateProvider)
      ..invalidate(healthConnectedProvider);
    await ref.read(todayViewModelProvider.notifier).refresh();
    await ref.read(reminderSyncProvider).syncAll();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Just Gulp',
    scaffoldMessengerKey: _messenger,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    themeMode: switch (ref.watch(preferencesProvider).value?.theme) {
      AppTheme.light => ThemeMode.light,
      AppTheme.dark => ThemeMode.dark,
      AppTheme.system || null => ThemeMode.system,
    },
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppTextsDelegate(),
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: _router,
  );
}
