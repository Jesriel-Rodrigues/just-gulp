import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:just_gulp/l10n/language.dart';

void main() {
  const pt = Locale('pt');
  const en = Locale('en');

  test('follows the languages of the phone, in their order', () {
    Locale phone(List<Locale> locales) =>
        localeFor(LanguageChoice.system, locales);

    expect(phone(const [Locale('pt', 'BR')]), pt);
    expect(phone(const [Locale('pt', 'PT')]), pt);
    expect(phone(const [Locale('en', 'GB')]), en);
    expect(phone(const [Locale('es'), Locale('pt', 'BR'), en]), pt);
  });

  test('is English when the phone uses neither language', () {
    expect(localeFor(LanguageChoice.system, const [Locale('es')]), en);
    expect(localeFor(LanguageChoice.system, const []), en);
  });

  test('reads the languages sent by Android, in their order', () {
    expect(localesFromTags('es-MX,pt-BR,en'), const [
      Locale('es'),
      Locale('pt'),
      Locale('en'),
    ]);
    expect(localesFromTags('zh-Hans-CN'), const [Locale('zh')]);
    expect(localesFromTags(''), isEmpty);
  });

  test('a choice made in the app wins over the phone', () {
    expect(localeFor(LanguageChoice.portuguese, const [en]), pt);
    expect(localeFor(LanguageChoice.english, const [pt]), en);
  });

  test('the measure follows the language until one is chosen', () {
    Measure measure(LanguageChoice language, MeasureChoice choice) =>
        measureFor(AppPreferences(language: language, measure: choice), const [
          Locale('es'),
        ]);

    for (final (language, choice, expected) in [
      (LanguageChoice.system, MeasureChoice.automatic, Measure.fluidOunces),
      (LanguageChoice.portuguese, MeasureChoice.automatic, Measure.metric),
      (LanguageChoice.english, MeasureChoice.metric, Measure.metric),
      (
        LanguageChoice.portuguese,
        MeasureChoice.fluidOunces,
        Measure.fluidOunces,
      ),
    ]) {
      expect(measure(language, choice), expected);
    }
  });
}
