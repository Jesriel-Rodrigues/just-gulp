const reminderPhrases = [
  'Que tal um copo agora?',
  'Uma pausa rápida para um gole.',
  'Seu copo está esperando.',
  'Levante, estique as pernas e beba água.',
  'Um copo agora e a meta fica mais perto.',
  'Faz um tempinho desde o último aviso. Bora?',
  'Água primeiro, depois o resto.',
  'Encha a garrafa e aproveite para beber.',
  'Só um copo. É rapidinho.',
  'Deixe um copo de água por perto.',
  'Um gole agora já ajuda.',
];

/// A different phrase for each reminder of a day, moving along every day.
String reminderPhrase(int index, DateTime day) {
  final days =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return reminderPhrases[(index + days) % reminderPhrases.length];
}
