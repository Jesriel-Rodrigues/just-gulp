import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models/app_preferences.dart';
import '../domain/volume.dart';
import '../l10n/app_texts.dart';
import '../l10n/language.dart';
import '../ui/core/preferences_view_model.dart';

/// The languages set on the phone, in order. Refreshed when they change.
final phoneLocalesProvider = Provider<List<Locale>>(
  (_) => PlatformDispatcher.instance.locales,
);

final localeProvider = Provider<Locale>(
  (ref) => localeFor(
    ref.watch(preferencesProvider.select((state) => state.value?.language)) ??
        LanguageChoice.system,
    ref.watch(phoneLocalesProvider),
  ),
);

final measureProvider = Provider<Measure>(
  (ref) => measureFor(
    ref.watch(preferencesProvider).value ?? const AppPreferences(),
    ref.watch(phoneLocalesProvider),
  ),
);

/// Only right once the preferences are loaded.
final textsProvider = Provider<AppTexts>(
  (ref) => AppTexts(ref.watch(localeProvider), ref.watch(measureProvider)),
);
