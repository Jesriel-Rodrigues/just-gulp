# Conquistas e desafios

Status: aprovado em 02/01/2027

## Objetivo

A pessoa vê o que já conseguiu e pode escolher um desafio de alguns dias.

## Conquistas

- Primeiro registro e primeira meta batida.
- 3, 7, 30 e 100 dias seguidos na meta.
- 10, 50 e 100 litros, somando todas as bebidas.

Uma conquista ganha fica para sempre, com a data, mesmo que a meta mude ou o registro seja apagado. Quem já usa o app recebe na primeira abertura as que o histórico garante, calculadas com a meta atual.

## Desafios

- **Semana na meta:** 7 dias seguidos.
- **Semana sem refrigerante:** 7 dias seguidos com registro e sem refrigerante. Cada dia conta quando termina, porque ainda dá tempo de beber um.
- **Manhã hidratada:** uma bebida antes das 10h, 5 dias seguidos.

Só um fica ativo por vez, e trocar ou desistir pede confirmação. O dia em que começa já conta. Se a pessoa falhar um dia, a contagem recomeça e o desafio continua ativo. Um desafio concluído pode ser feito de novo, e a tela mostra quantas vezes foi concluído.

## Como funciona

- As regras ficam em `lib/domain/achievements.dart`, sem depender de tela nem de banco.
- O banco passa para a versão 4, com as tabelas `achievements`, `challenges` e `goals`. Os nomes salvos não podem mudar.
- O cálculo roda com o app aberto, a cada mudança nos registros ou na meta. O que foi bebido pelo widget ou pela notificação é contado na próxima abertura.
- O aviso aparece dentro do app, com um botão para ver. Ele espera a mensagem do registro sair e volta se outra mensagem o tirar da tela. Não há notificação.
- A tabela `goals` guarda a meta a partir de cada dia. Mudar a meta vale daquele dia em diante: não dá conquistas do passado nem apaga os dias de um desafio. A tela Hoje e o Histórico usam a mesma conta, e a linha do gráfico mostra a meta atual.

## Fora desta entrega

- Conquistas no widget e compartilhamento.
