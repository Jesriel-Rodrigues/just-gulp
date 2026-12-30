import 'dart:ui';

import '../domain/models/app_preferences.dart';
import '../domain/volume.dart';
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

Measure measureFor(AppPreferences preferences, List<Locale> phoneLocales) =>
    switch (preferences.measure) {
      MeasureChoice.metric => Measure.metric,
      MeasureChoice.fluidOunces => Measure.fluidOunces,
      MeasureChoice.automatic =>
        localeFor(preferences.language, phoneLocales).languageCode == 'en'
            ? Measure.fluidOunces
            : Measure.metric,
    };
