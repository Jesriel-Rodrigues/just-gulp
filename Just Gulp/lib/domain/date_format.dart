const _weekdays = ['seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.', 'dom.'];
const _months = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

String _short(DateTime day) => '${day.day}/${day.month}';

String formatDay(DateTime day) =>
    '${_weekdays[day.weekday - 1]}, ${_short(day)}';

String formatMonth(DateTime day) => '${_months[day.month - 1]} de ${day.year}';

String formatRange(DateTime first, DateTime last) =>
    '${_short(first)} a ${_short(last)}';

/// The first letter of the weekday, as in calendars.
String weekdayLetter(DateTime day) =>
    _weekdays[day.weekday - 1][0].toUpperCase();
