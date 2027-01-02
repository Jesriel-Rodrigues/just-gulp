// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get today => 'Hoje';

  @override
  String get now => 'Agora';

  @override
  String get history => 'Histórico';

  @override
  String get settings => 'Configurações';

  @override
  String get help => 'Ajuda';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Salvar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get undo => 'Desfazer';

  @override
  String get add => 'Adicionar';

  @override
  String get allow => 'Permitir';

  @override
  String get pause => 'Pausar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get notNow => 'Agora não';

  @override
  String todayAt(String time) {
    return 'Hoje, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Ontem, $time';
  }

  @override
  String get dayPattern => 'EEE, d MMM';

  @override
  String get shortDayPattern => 'd MMM';

  @override
  String get fullDayPattern => 'd MMM y';

  @override
  String monthOfYear(String month, String year) {
    return '$month de $year';
  }

  @override
  String dayRange(String first, String last) {
    return '$first – $last';
  }

  @override
  String ofGoal(String goal) {
    return 'de $goal';
  }

  @override
  String missingForGoal(String amount) {
    return 'faltam $amount';
  }

  @override
  String get goalMet => 'Meta batida!';

  @override
  String get dropletAsleep => 'Gota com sono';

  @override
  String get dropletWaking => 'Gota acordando';

  @override
  String get dropletContent => 'Gota contente';

  @override
  String get dropletExcited => 'Gota animada';

  @override
  String get dropletPartying => 'Gota festejando';

  @override
  String get goalMetLabel => 'Meta batida';

  @override
  String streak(int days) {
    return '$days dias seguidos na meta';
  }

  @override
  String get achievements => 'Conquistas';

  @override
  String get achievementsNotLoaded => 'Não foi possível carregar as conquistas';

  @override
  String get see => 'Ver';

  @override
  String newAchievement(String name) {
    return 'Nova conquista: $name';
  }

  @override
  String newAchievements(int count) {
    return '$count conquistas novas';
  }

  @override
  String get locked => 'Bloqueada';

  @override
  String get firstDrink => 'Primeiro registro';

  @override
  String get firstGoal => 'Primeira meta batida';

  @override
  String litersDrunk(int liters) {
    return '$liters litros bebidos';
  }

  @override
  String litersOf(String drunk, int liters) {
    return '$drunk de $liters L';
  }

  @override
  String daysOf(int done, int total) {
    return '$done de $total dias';
  }

  @override
  String get challenges => 'Desafios';

  @override
  String get challengesHint =>
      'Um por vez. Se falhar um dia, a contagem recomeça.';

  @override
  String challengeDone(String name) {
    return 'Desafio concluído: $name';
  }

  @override
  String get weekOnGoal => 'Semana na meta';

  @override
  String get weekOnGoalHint => 'Bata a meta 7 dias seguidos.';

  @override
  String get weekWithoutSoda => 'Semana sem refrigerante';

  @override
  String get weekWithoutSodaHint =>
      'Registre o que beber por 7 dias seguidos, sem refrigerante. Cada dia conta quando termina.';

  @override
  String get earlyMornings => 'Manhã hidratada';

  @override
  String get earlyMorningsHint =>
      'Beba algo antes das 10h por 5 dias seguidos.';

  @override
  String get startChallenge => 'Começar';

  @override
  String get giveUp => 'Desistir';

  @override
  String get askGiveUp => 'Desistir do desafio?';

  @override
  String get askSwitchChallenge =>
      'Trocar de desafio? Os dias do atual serão perdidos.';

  @override
  String get switchChallenge => 'Trocar';

  @override
  String timesDone(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Concluído $times vezes',
      one: 'Concluído 1 vez',
    );
    return '$_temp0';
  }

  @override
  String get otherAmount => 'Outra bebida ou quantidade';

  @override
  String get whatYouDrank => 'O que você bebeu?';

  @override
  String get water => 'Água';

  @override
  String get coffee => 'Café';

  @override
  String get tea => 'Chá';

  @override
  String get juice => 'Suco';

  @override
  String get milk => 'Leite';

  @override
  String get soda => 'Refrigerante';

  @override
  String get noDrinksToday => 'Nenhum registro hoje';

  @override
  String get drinksNotLoaded => 'Não foi possível carregar os registros';

  @override
  String get deleteDrink => 'Apagar registro';

  @override
  String askLog(String amount) {
    return 'Registrar $amount?';
  }

  @override
  String logged(String amount) {
    return '$amount registrados';
  }

  @override
  String loggedYesterday(String amount, String time) {
    return '$amount registrados ontem, às $time';
  }

  @override
  String deleted(String amount) {
    return '$amount apagados';
  }

  @override
  String get noticesFailed =>
      'Registrado, mas os avisos não foram atualizados.';

  @override
  String get settingNoticesFailed =>
      'Salvo, mas os avisos não foram atualizados.';

  @override
  String get saveFailed => 'Não foi possível salvar. Tente de novo.';

  @override
  String get deleteFailed => 'Não foi possível apagar. Tente de novo.';

  @override
  String get pauseReminders => 'Pausar lembretes por hoje';

  @override
  String get resumeReminders => 'Retomar lembretes';

  @override
  String get askPause => 'Pausar os lembretes até amanhã?';

  @override
  String get remindersPaused => 'Lembretes pausados até amanhã';

  @override
  String get amount => 'Quantidade';

  @override
  String get inMl => 'Em ml';

  @override
  String get inLiters => 'Em litros';

  @override
  String get amountOutOfRange => 'Informe de 1 ml a 5 L';

  @override
  String get inFluidOunces => 'Em fl oz';

  @override
  String get fluidOuncesOutOfRange => 'Informe até 166 fl oz';

  @override
  String get week => 'Semana';

  @override
  String get month => 'Mês';

  @override
  String get previousPeriod => 'Período anterior';

  @override
  String get nextPeriod => 'Próximo período';

  @override
  String get historyNotLoaded => 'Não foi possível carregar o histórico';

  @override
  String get noDrinksInPeriod => 'Nenhum registro neste período';

  @override
  String get averagePerDay => 'média por dia com registro';

  @override
  String get daysOnGoal => 'dias com a meta batida';

  @override
  String countOf(int count, int total) {
    return '$count de $total';
  }

  @override
  String get tapBar => 'Toque em uma barra para ver o dia';

  @override
  String goalLine(String goal) {
    return 'Meta: $goal';
  }

  @override
  String get settingsNotLoaded => 'Não foi possível carregar as configurações';

  @override
  String get dailyGoal => 'Meta diária';

  @override
  String get defaultAmount => 'Quantidade padrão';

  @override
  String get defaultAmountHint => 'Usada no botão \"Bebi\" da notificação';

  @override
  String get goalAndDrinks => 'Meta e bebidas';

  @override
  String get remindersAndSummary => 'Lembretes e resumo';

  @override
  String get application => 'Aplicativo';

  @override
  String get reminders => 'Lembretes';

  @override
  String remindersPerDay(
    int count,
    int firstHour,
    String first,
    int lastHour,
    String last,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      firstHour,
      locale: localeName,
      other: 'das',
      one: 'da',
      zero: 'da',
    );
    String _temp1 = intl.Intl.pluralLogic(
      lastHour,
      locale: localeName,
      other: 'às',
      one: 'à',
      zero: 'à',
    );
    return '$count lembretes por dia, $_temp0 $first $_temp1 $last';
  }

  @override
  String oneReminderPerDay(int hour, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      hour,
      locale: localeName,
      other: 'às',
      one: 'à',
      zero: 'à',
    );
    return '1 lembrete por dia, $_temp0 $time';
  }

  @override
  String get remindersOff => 'Desligados';

  @override
  String get hourPattern => 'H\'h\'';

  @override
  String get hourAndMinutesPattern => 'H\'h\'mm';

  @override
  String get start => 'Início';

  @override
  String get end => 'Fim';

  @override
  String get interval => 'Intervalo';

  @override
  String get remindEvery => 'Avisar a cada';

  @override
  String get startAfterEnd => 'O início precisa ser antes do fim';

  @override
  String get summaryBeforeStart => 'O resumo precisa ser depois do início';

  @override
  String get skipAfterDrink => 'Pular se acabou de beber';

  @override
  String get skipAfterDrinkHint => 'Sem lembrete logo depois de um registro';

  @override
  String get stopAtGoal => 'Parar ao bater a meta';

  @override
  String get stopAtGoalHint => 'Sem mais lembretes naquele dia';

  @override
  String get dailySummary => 'Resumo do dia';

  @override
  String get quickAmounts => 'Botões de quantidade';

  @override
  String removeAmount(String amount) {
    return 'Remover $amount';
  }

  @override
  String get look => 'Aparência';

  @override
  String get fromPhone => 'Celular';

  @override
  String get lightLook => 'Claro';

  @override
  String get darkLook => 'Escuro';

  @override
  String get language => 'Idioma';

  @override
  String get measures => 'Medidas';

  @override
  String get automatic => 'Automática';

  @override
  String get healthHint => 'Envia a água que você registrar a partir de agora';

  @override
  String get healthDenied =>
      'Sem a permissão, a água não vai para o Health Connect.';

  @override
  String get healthNotInstalled => 'Instale o Health Connect e tente de novo.';

  @override
  String get healthUnavailable =>
      'O Health Connect não funciona neste celular.';

  @override
  String get notificationsOff => 'As notificações estão desligadas';

  @override
  String get notificationsOffHint =>
      'Sem elas, os lembretes e o resumo do dia não aparecem.';

  @override
  String get openSettings => 'Abrir configurações';

  @override
  String get remindersMayBeLate => 'Os lembretes podem atrasar';

  @override
  String get remindersMayBeLateHint =>
      'Permita \"Alarmes e lembretes\" para receber na hora certa.';

  @override
  String get welcomeGoal => 'Quanto você quer beber?';

  @override
  String welcomeGoalText(String amount) {
    return 'Sugerimos $amount por dia. Se um profissional de saúde indicou outro valor, use o dele.';
  }

  @override
  String get twoLiters => '2 litros';

  @override
  String get welcomeTime => 'Quando posso avisar?';

  @override
  String get welcomeTimeText =>
      'Os lembretes chegam dentro desse horário, todos os dias.';

  @override
  String get welcomeNotices => 'Posso mandar avisos?';

  @override
  String get welcomeNoticesText =>
      'É assim que os lembretes e o resumo do dia chegam até você. Dá para registrar a água direto no aviso, sem abrir o app.';

  @override
  String get allowNotices => 'Permitir avisos';

  @override
  String get noReminders => 'Os lembretes não chegam?';

  @override
  String get noRemindersText =>
      'Alguns celulares fecham apps para economizar bateria e os avisos param junto. Escolha a marca do seu para ver como liberar.';

  @override
  String get menuNamesMayChange =>
      'Os nomes podem mudar conforme a versão do celular. Se não achar, use a busca das Configurações.';

  @override
  String get xiaomi => 'Xiaomi, Redmi e POCO';

  @override
  String get xiaomiStep1 =>
      'Abra Configurações, Apps e procure \"Início automático\" (em alguns modelos fica em Permissões).';

  @override
  String get xiaomiStep2 => 'Ative o Just Gulp na lista.';

  @override
  String get xiaomiStep3 =>
      'Volte em Apps, abra o Just Gulp e toque em \"Economia de bateria\".';

  @override
  String get xiaomiStep4 => 'Escolha \"Sem restrições\".';

  @override
  String get huawei => 'Huawei e Honor';

  @override
  String get huaweiStep1 =>
      'Abra Configurações, Bateria e \"Inicialização de aplicativos\".';

  @override
  String get huaweiStep2 =>
      'Encontre o Just Gulp e desligue \"Gerenciar automaticamente\".';

  @override
  String get huaweiStep3 => 'Deixe ligadas as três opções que aparecem.';

  @override
  String get samsungStep1 =>
      'Abra Configurações, \"Assistência do aparelho\" e Bateria.';

  @override
  String get samsungStep2 => 'Toque em \"Limites de uso em segundo plano\".';

  @override
  String get samsungStep3 =>
      'Abra \"Aplicativos nunca suspensos\" e adicione o Just Gulp.';

  @override
  String get otherBrands => 'Outras marcas';

  @override
  String get otherBrandsStep1 => 'Abra Configurações, Apps e Just Gulp.';

  @override
  String get otherBrandsStep2 =>
      'Toque em Bateria e escolha a opção sem restrições.';

  @override
  String drank(String amount) {
    return 'Bebi $amount';
  }

  @override
  String get drankWater => 'Bebi água';

  @override
  String get snooze => 'Lembrar em 5 min';

  @override
  String get reminderTitle => 'Hora de beber água';

  @override
  String get snoozedReminder => 'Já se passaram 5 minutos.';

  @override
  String summaryOf(String day) {
    return 'Resumo de $day';
  }

  @override
  String get summaryEmpty => 'Nenhum registro no dia.';

  @override
  String summaryGoalMet(String total) {
    return 'Meta batida! Você bebeu $total.';
  }

  @override
  String summaryBelowGoal(String total, String goal) {
    return 'Você bebeu $total de $goal.';
  }

  @override
  String get remindersChannel => 'Avisos para beber água';

  @override
  String get summaryChannel => 'Total bebido, no fim do dia';

  @override
  String get phrase1 => 'Que tal um copo agora?';

  @override
  String get phrase2 => 'Uma pausa rápida para um gole.';

  @override
  String get phrase3 => 'Seu copo está esperando.';

  @override
  String get phrase4 => 'Levante, estique as pernas e beba água.';

  @override
  String get phrase5 => 'Um copo agora e a meta fica mais perto.';

  @override
  String get phrase6 => 'Faz um tempinho desde o último aviso. Bora?';

  @override
  String get phrase7 => 'Água primeiro, depois o resto.';

  @override
  String get phrase8 => 'Encha a garrafa e aproveite para beber.';

  @override
  String get phrase9 => 'Só um copo. É rapidinho.';

  @override
  String get phrase10 => 'Deixe um copo de água por perto.';

  @override
  String get phrase11 => 'Um gole agora já ajuda.';
}
