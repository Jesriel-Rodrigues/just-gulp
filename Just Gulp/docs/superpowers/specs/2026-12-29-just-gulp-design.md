# Just Gulp: design da primeira versão

Status: aprovado em 29/12/2026

## Objetivo

Lembrar a pessoa de beber água ao longo do dia, registrar quanto ela bebeu e informar o total no fim do dia.

## O que o app faz

- Envia lembretes em horários fixos, calculados a partir de início, fim e intervalo. Exemplo: das 8h às 22h, a cada 1h.
- Permite responder pela própria notificação, sem abrir o app: "Bebi 200 ml" registra a quantidade padrão e "Lembrar em 5 min" repete o aviso.
- Registra a quantidade bebida em ml ou litros, com botões de 200, 300 e 500 ml e a opção "Outra quantidade". Os botões de quantidade pedem confirmação antes de registrar.
- Mostra na tela inicial o total e os registros de hoje. Um registro errado pode ser apagado.
- Envia uma notificação com o total do dia, em horário configurável.

Ficam fora desta versão: conta, servidor, meta diária, gráficos e histórico de outros dias. Os registros antigos continuam salvos no celular.

## Telas

```
Hoje                    ⚙     Configurações
         1,4 L                Lembretes       [ligado]
                              Início            08:00
[200 ml] [300 ml] [500]       Fim               22:00
[ Outra quantidade ]          Intervalo           1 h
                              Quantidade padrão 200 ml
14:10  300 ml        ✕        Resumo do dia     21:00
11:05  500 ml        ✕

Notificação
┌────────────────────────────────────┐
│ Just Gulp                    15:00 │
│ Hora de beber água                 │
│ [Bebi 200 ml]   [Lembrar em 5 min] │
└────────────────────────────────────┘
```

## Regras

- Valores iniciais: das 8h às 22h, a cada 1h, quantidade padrão de 200 ml, resumo às 21h.
- A quantidade padrão pode ser alterada nas configurações e vale para o botão da notificação. O texto do botão mostra o valor atual.
- Tocar em um dos botões fecha a notificação. Um registro feito por engano pode ser apagado no app.
- Um lembrete sem resposta some sozinho depois de um intervalo, para não acumular avisos.
- "Lembrar em 5 min" repete o aviso uma vez, com os mesmos botões, e pode ser usado de novo. Só existe um adiamento por vez. Registrar água cancela o adiamento pendente.
- Intervalos disponíveis: 30 min, 1h, 1h30, 2h e 3h. O início precisa ser antes do fim, no mesmo dia. O resumo precisa ser depois do início.
- Cada registro aceita de 1 ml a 5.000 ml. O valor é guardado em ml.
- O dia vira à meia-noite, no horário do celular.
- Totais a partir de 1.000 ml aparecem em litros. Abaixo disso, em ml.
- Água registrada depois do resumo entra no total da tela, mas não gera outra notificação.
- Sem nenhum registro, o resumo diz que nada foi registrado no dia.

## Notificações

Cada horário de lembrete vira uma notificação local que se repete todos os dias, mesmo sem abrir o app. Mudar a configuração cancela os lembretes e os agenda de novo.

O texto de uma notificação local é definido quando ela é agendada. Por isso, o app reagenda o resumo de hoje sempre que um registro é criado ou apagado. Os resumos dos seis dias seguintes ficam agendados com o texto de "nada registrado" e são renovados quando o app abre. Depois de uma semana sem abrir, os resumos param e os lembretes continuam.

Os botões funcionam com o app fechado. O toque roda código em segundo plano, separado da tela: "Bebi" salva o registro no banco e reagenda o resumo de hoje; "Lembrar em 5 min" agenda um aviso único. Quando o app volta para a tela, ele recarrega os registros. Se a quantidade padrão mudar, os lembretes são reagendados para atualizar o texto do botão.

O máximo é de 48 lembretes, 7 resumos e 1 adiamento, abaixo do limite de 64 notificações agendadas do iOS.

No Android:

- A partir do Android 13, a pessoa precisa autorizar as notificações.
- Para tocar na hora certa, o app pede também a permissão "Alarmes e lembretes". Sem ela, os avisos ainda funcionam, mas podem atrasar até cerca de uma hora, ou mais com economia de bateria.
- Se uma permissão for negada, o app continua registrando água e mostra um aviso com atalho para as configurações.
- Os agendamentos são refeitos quando o celular reinicia.
- Alguns aparelhos, como Xiaomi e Huawei, bloqueiam apps em segundo plano. O app não consegue contornar isso; a pessoa precisa liberar nas configurações do aparelho.

## Arquitetura

MVVM oficial do Flutter, sem camada de use cases.

```
lib/
  ui/
    core/            tema e widgets comuns
    today/           view_models/ e widgets/
    settings/        view_models/ e widgets/
  domain/models/     DrinkEntry, ReminderSettings
  data/
    repositories/    DrinkRepository, SettingsRepository, ReminderRepository
    services/        banco local, preferências, notificações
  routing/
```

- `DrinkRepository` guarda e lê os registros.
- `SettingsRepository` guarda e lê a configuração.
- `ReminderRepository` calcula os horários e agenda lembretes e resumos.
- Os ViewModels coordenam os repositórios, que não se conhecem.

Bibliotecas: Riverpod, go_router, freezed, sqflite (registros), shared_preferences (configuração) e flutter_local_notifications com timezone e flutter_timezone.

## Abordagens consideradas

1. **Horários fixos (escolhida).** Previsível, simples e independente de a pessoa abrir o app. Pode avisar logo depois de ela beber.
2. **Contado a partir do último gole.** Incomoda menos, mas depende de a pessoa registrar sempre e exige reagendar os avisos a cada registro.

## Plataforma

Android primeiro. O código fica compatível com iPhone, mas gerar e testar essa versão exige um Mac.

## Testes

- Unidade: cálculo dos horários, virada do dia, soma e formatação do total, validação da quantidade, repositórios e ViewModels com serviços falsos.
- Widget: registrar e apagar água, mudar a configuração, permissão negada.
- No aparelho ou emulador: lembrete com o app fechado, os dois botões com o app fechado, lembrete após reiniciar e resumo com o total correto.
