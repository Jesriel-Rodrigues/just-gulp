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

/// From language tags like "pt-BR,en-US". Only the language matters here.
List<Locale> localesFromTags(String tags) => [
  for (final tag in tags.split(','))
    if (tag.split('-').first case final language when language.isNotEmpty)
      Locale(language),
];

Measure measureFor(AppPreferences preferences, List<Locale> phoneLocales) =>
    switch (preferences.measure) {
      MeasureChoice.metric => Measure.metric,
      MeasureChoice.fluidOunces => Measure.fluidOunces,
      MeasureChoice.automatic =>
        localeFor(preferences.language, phoneLocales).languageCode == 'en'
            ? Measure.fluidOunces
            : Measure.metric,
    };
