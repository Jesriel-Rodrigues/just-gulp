import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object?> read(String language) =>
      jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
          as Map<String, Object?>;
  Set<String> keys(Map<String, Object?> texts) => {
    for (final key in texts.keys)
      if (!key.startsWith('@')) key,
  };
  // A brace right after a word holds the text of a plural, as in `other{das}`.
  Set<String> placeholders(Object? text) => {
    for (final match in RegExp(r'(?<!\w)\{(\w+)\}').allMatches('$text'))
      match[1]!,
  };

  // A missing text would be shown in Portuguese without any warning.
  test('every text exists in both languages, with the same values', () {
    final pt = read('pt');
    final en = read('en');

    expect(keys(en), keys(pt));
    for (final key in keys(pt)) {
      expect(placeholders(en[key]), placeholders(pt[key]), reason: key);
    }
  });
}
