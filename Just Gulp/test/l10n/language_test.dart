import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/app_preferences.dart';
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

  test('a choice made in the app wins over the phone', () {
    expect(localeFor(LanguageChoice.portuguese, const [en]), pt);
    expect(localeFor(LanguageChoice.english, const [pt]), en);
  });
}
