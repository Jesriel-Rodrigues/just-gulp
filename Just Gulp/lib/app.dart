import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'config/providers.dart';
import 'config/texts_provider.dart';
import 'domain/models/app_preferences.dart';
import 'l10n/app_localizations.dart';
import 'l10n/app_texts.dart';
import 'notifications/reminder_sync.dart';
import 'routing/router.dart';
import 'ui/achievements/view_models/achievements_view_model.dart';
import 'ui/achievements/widgets/achievement_look.dart';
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

class _JustGulpAppState extends ConsumerState<JustGulpApp>
    with WidgetsBindingObserver {
  final _router = createRouter();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_refresh()));
    WidgetsBinding.instance.addObserver(this);
    unawaited(_start());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) =>
      ref.invalidate(phoneLocalesProvider);

  /// What was written outside the screens has to be written again.
  Future<void> _updateTexts() async {
    unawaited(_updateShortcut());
    try {
      await ref.read(reminderSyncProvider).syncAll();
    } catch (error, stack) {
      reportFailure(error, stack);
      if (_messenger.currentState case final messenger?) {
        showMessage(
          messenger,
          ref.read(textsProvider).l10n.settingNoticesFailed,
        );
      }
    }
  }

  Future<void> _updateShortcut() async {
    final amountMl = ref.read(settingsViewModelProvider).value?.defaultAmountMl;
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
    // The shortcut may have just opened the app, still without a language or a
    // screen to show the message on. Only the message waits for them.
    Future<void> show(String Function(AppTexts texts) message) async {
      await _loadPreferences();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      if (_messenger.currentState case final messenger?) {
        showMessage(messenger, message(ref.read(textsProvider)));
      }
    }

    final result = await ref
        .read(todayViewModelProvider.notifier)
        .add(
          amountMl,
          onSaved: () => unawaited(
            show((texts) => texts.l10n.logged(texts.volume(amountMl))),
          ),
        );
    if (result == ChangeResult.noticesFailed) {
      await show((texts) => texts.l10n.noticesFailed);
    }
    if (result == ChangeResult.failed) {
      await show((texts) => texts.l10n.saveFailed);
    }
  }

  Future<void> _start() async {
    // First in the queue, as it prepares the notices for the other changes. It
    // waits for the language by itself.
    final synced = ref.read(reminderSyncProvider).syncAll()..ignore();
    unawaited(ref.read(shortcutServiceProvider).init(_addFromShortcut));
    final notifications = ref.read(notificationServiceProvider);
    // Until they are loaded, the language may be the wrong one.
    final preferences = await _loadPreferences();
    if (!mounted) return;
    ref
      ..listenManual(textsProvider, (_, _) => unawaited(_updateTexts()))
      ..listenManual(
        settingsViewModelProvider.select((s) => s.value?.defaultAmountMl),
        (_, _) => unawaited(_updateShortcut()),
        fireImmediately: true,
      )
      ..listenManual(achievementsProvider, (_, next) {
        if (next.hasValue) unawaited(_announceNews());
      }, fireImmediately: true);
    await synced;
    // On the first opening, the welcome steps explain it before asking.
    if (preferences.welcomeDone &&
        !await notifications.notificationsAllowed()) {
      await notifications.requestNotifications();
      if (mounted) ref.invalidate(permissionStateProvider);
    }
  }

  /// Tells what was just earned, without a notification.
  Future<void> _announceNews() async {
    final news = ref.read(achievementsProvider.notifier).takeNews();
    final l10n = ref.read(textsProvider).l10n;
    final texts = [
      for (final challenge in news.challenges)
        l10n.challengeDone(challenge.title(l10n)),
      if (news.achievements.length > 1)
        l10n.newAchievements(news.achievements.length)
      else
        for (final achievement in news.achievements)
          l10n.newAchievement(achievement.title(l10n)),
    ];
    if (texts.isEmpty) return;
    // The app may have just opened, still without a screen to show it on.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    if (_messenger.currentState case final messenger?) {
      for (final text in texts) {
        showNews(
          messenger,
          text,
          action: SnackBarAction(label: l10n.see, onPressed: _seeAchievements),
        );
      }
    }
  }

  void _seeAchievements() {
    const path = '/achievements';
    final shown = _router.routerDelegate.currentConfiguration.last;
    if (shown.matchedLocation != path) _router.push(path);
  }

  Future<AppPreferences> _loadPreferences() async {
    try {
      return await ref.read(preferencesProvider.future);
    } catch (error, stack) {
      reportFailure(error, stack);
      return const AppPreferences(welcomeDone: true);
    }
  }

  /// The day, the permissions or the drinks may have changed while away.
  Future<void> _refresh() async {
    if (ref.read(preferencesProvider).hasError) {
      ref.invalidate(preferencesProvider);
    }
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
    locale: ref.watch(localeProvider),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppTextsDelegate(ref.watch(measureProvider)),
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: _router,
  );
}
