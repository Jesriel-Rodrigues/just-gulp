# Gota animada

Status: aprovado em 01/01/2027

## Objetivo

A tela Hoje ganha um personagem, uma gota que enche conforme a pessoa bebe e mostra como o dia está indo.

## Caminhos considerados

- **Desenhar pelo código (escolhido).** Quase não aumenta o app, a água sobe aos poucos e as cores seguem o tema.
- **Imagens prontas.** Pesam mais e não mostram o nível exato.
- **Animação do Rive ou Lottie.** Traz uma dependência nova e um arquivo feito em outro programa.

## Como funciona

- Fica acima do total do dia.
- Tem cinco expressões: com sono (nada bebido), acordando (menos de 1/3 da meta), contente (menos de 2/3), animada (até a meta) e festejando (meta batida).
- Quem bebeu pouco vê a gota com sono. Ela nunca fica triste nem dá bronca.
- Pula a cada bebida registrada, também pelo widget ou pela notificação com o app aberto. Ao apagar um registro, só o nível desce.
- Fica parada quando o celular está com as animações desligadas.
- O leitor de tela diz como ela está.
- A lista do dia fica num cartão de vidro: translúcido, com borda clara e sem sombra, para a água aparecer subindo atrás. Foi escolhido entre ele, a lista sem cartão e uma cápsula por registro.

## Fora desta entrega

- Gota no widget e nas notificações.

## Plano

1. `dropletMood` em `lib/domain/droplet_mood.dart`, com testes.
2. `Droplet` em `lib/ui/today/widgets/droplet.dart`, cores em `theme.dart` e textos nos dois idiomas.
3. Gota na tela Hoje e conferência no emulador, nos dois temas.
4. Tirar o item do `docs/BACKLOG.md`.
