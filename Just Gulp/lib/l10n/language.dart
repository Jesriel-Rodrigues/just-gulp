import 'dart:ui';

import '../domain/models/app_preferences.dart';
import 'app_localizations.dart';

/// The language to show, given the ones set on the phone, in order.
Locale localeFor(LanguageChoice choice, List<Locale> phoneLocales) =>
    switch (choice) {
      LanguageChoice.portuguese => const Locale('pt'),
      LanguageChoice.english => const Locale('en'),
      LanguageChoice.system => Locale(
        phoneLocales
                .where(AppLocalizations.delegate.isSupported)
                .firstOrNull
                ?.languageCode ??
            'en',
      ),
    };
