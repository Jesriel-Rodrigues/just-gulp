# Avisos certos ao mudar fuso, relógio ou idioma

Status: aprovado em 31/12/2026

## Objetivo

Os lembretes, o resumo e o widget se acertam sozinhos quando o celular muda de fuso, de relógio ou de idioma, sem a pessoa abrir o app. Um lembrete das 8h toca às 8h do lugar onde ela está.

## Caminhos considerados

- **Ouvir o aviso do Android (escolhido).** O app só trabalha quando algo muda.
- **Conferir de tempos em tempos.** Gasta bateria e deixa os avisos errados por horas.

## Como funciona

- `PhoneChangeReceiver` recebe a mudança de fuso, de relógio e de idioma e aciona o código Dart em segundo plano por `BackgroundWork`.
- `BackgroundWork` substitui o mecanismo do plugin `home_widget`, que perdia tarefas: ao iniciar com o app fechado, o Dart às vezes respondia antes de o Android escutar. O botão do widget tinha o mesmo defeito e podia não registrar a água. Agora os dois usam `BackgroundWork`, que escuta antes de iniciar e mantém o processo vivo até o fim.
- O Android não avisa quando o horário de verão começa ou termina. O receptor marca um alarme para a próxima mudança do fuso atual e o refaz ao abrir o app, ao ligar o celular, ao atualizar o app e a cada mudança.
- Os idiomas vão junto do pedido, para o texto não depender do último idioma salvo.
- As tarefas em segundo plano rodam uma de cada vez, para duas mudanças seguidas não misturarem horários.
- Ao ligar o celular, os avisos também são refeitos, porque a mudança pode ter acontecido com ele desligado.
- Com o app fora da tela, só o código em segundo plano escreve os avisos. O app aberto em segundo plano pode ainda não saber do idioma novo.
- Se o relógio pular para depois da hora do resumo, o resumo antigo é cancelado. Senão, ele tocaria de madrugada.
- Ao ligar o celular, um resumo que venceu com ele desligado é mantido, e o Android o entrega atrasado.
- Um "me lembre em 5 minutos" pendente é refeito no idioma novo e nunca espera mais de 5 minutos.
- Quem escreve os lembretes lê os registros de novo no fim, porque outro botão pode ter salvado água enquanto isso.
- O próximo toque no widget espera o Health Connect por no máximo 2 segundos.

## Fora desta entrega

- iPhone.
- Avisos vencidos que chegam juntos ao ligar o celular.
- Texto do atalho no ícone do app: continua no idioma antigo até abrir o app.

## Plano

1. Idiomas enviados pelo Android (`localesFromTags`) e atualização completa (`NotificationActionHandler.refresh`, `ReminderRepository.cancelLateSummary`), com testes.
2. Entrada em segundo plano (`backgroundWork` em `background_entry.dart`) e `BackgroundWork.kt`, com fila.
3. `PhoneChangeReceiver`, `DrinkReceiver`, manifesto e `MainActivity`.
4. Conferência num emulador separado, com o app fechado: fuso, relógio, idioma e horário de verão.
5. Tirar os dois itens do `docs/BACKLOG.md`.
