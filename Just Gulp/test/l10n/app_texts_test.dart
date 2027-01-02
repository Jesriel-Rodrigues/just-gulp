import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/domain/models/reminder_settings.dart';
import 'package:just_gulp/domain/volume.dart';
import 'package:just_gulp/l10n/app_texts.dart';

import '../../testing/localized_app.dart';

void main() {
  test('dates in Portuguese', () {
    final day = DateTime(2026, 12, 29);

    expect(ptTexts.day(day), 'ter, 29 dez');
    expect(ptTexts.day(DateTime(2027, 1, 2)), 'sáb, 2 jan');
    expect(ptTexts.month(day), 'Dezembro de 2026');
    expect(
      ptTexts.dayRange(DateTime(2026, 12, 27), DateTime(2027, 1, 2)),
      '27 dez – 2 jan',
    );
    expect(
      [
        for (var i = 27; i < 34; i++)
          ptTexts.weekdayLetter(DateTime(2026, 12, i)),
      ],
      ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'],
    );
  });

  test('goal label shows what is missing or that the goal was met', () {
    expect(ptTexts.goalLabel(0, 2000), 'faltam 2 L');
    expect(ptTexts.goalLabel(900, 2000), 'faltam 1,1 L');
    expect(ptTexts.goalLabel(1999, 2000), 'faltam 1 ml');
    expect(ptTexts.goalLabel(2000, 2000), 'Meta batida!');
    expect(ptTexts.goalLabel(2500, 2000), 'Meta batida!');
  });

  test('the reminders of a day fit in a sentence', () {
    final enTexts = AppTexts(const Locale('en'), Measure.metric);
    const settings = ReminderSettings();

    expect(
      ptTexts.reminderPlan(settings),
      '15 lembretes por dia, das 8h às 22h',
    );
    expect(
      enTexts.reminderPlan(settings),
      '15 reminders a day, from 08:00 to 22:00',
    );
    // The last one that fires, not the end that was chosen.
    expect(
      ptTexts.reminderPlan(
        settings.copyWith(startMinutes: 8 * 60 + 30, intervalMinutes: 120),
      ),
      '7 lembretes por dia, das 8h30 às 20h30',
    );
    expect(
      ptTexts.reminderPlan(
        settings.copyWith(startMinutes: 21 * 60 + 30, intervalMinutes: 60),
      ),
      '1 lembrete por dia, às 21h30',
    );
    expect(
      ptTexts.reminderPlan(settings.copyWith(enabled: false)),
      'Desligados',
    );
  });

  test('one in the morning is singular in Portuguese', () {
    const settings = ReminderSettings(startMinutes: 60, endMinutes: 9 * 60);

    expect(ptTexts.reminderPlan(settings), '9 lembretes por dia, da 1h às 9h');
    expect(
      ptTexts.reminderPlan(
        settings.copyWith(startMinutes: 0, endMinutes: 90, intervalMinutes: 30),
      ),
      '4 lembretes por dia, da 0h à 1h30',
    );
    expect(
      ptTexts.reminderPlan(settings.copyWith(endMinutes: 90)),
      '1 lembrete por dia, à 1h',
    );
  });

  test('dates, numbers and amounts in English', () {
    final texts = AppTexts(const Locale('en'), Measure.fluidOunces);

    expect(texts.day(DateTime(2026, 12, 29)), 'Tue, Dec 29');
    expect(texts.month(DateTime(2026, 12)), 'December 2026');
    expect(
      texts.dayRange(DateTime(2026, 12, 27), DateTime(2027, 1, 2)),
      'Dec 27 – Jan 2',
    );
    expect(texts.volume(250), '8.3 fl oz');
    expect(texts.goalLabel(240, 1920), '56 fl oz to go');
    expect(texts.suggestedGoal, '64 fl oz');
    expect(AppTexts(const Locale('en'), Measure.metric).volume(1400), '1.4 L');
  });
}
