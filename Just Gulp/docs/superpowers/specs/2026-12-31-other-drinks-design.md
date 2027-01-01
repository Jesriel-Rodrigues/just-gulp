# Outras bebidas

Status: aprovado em 31/12/2026

## Objetivo

Registrar café, chá, suco, leite e refrigerante, além da água.

## Decisões

- **Toda bebida conta igual.** 200 ml de café somam 200 ml na meta. A alternativa era dar um peso a cada uma, mas os pesos variam de fonte para fonte e o total deixaria de bater com o que foi bebido.
- Sem bebidas alcoólicas.
- Os botões rápidos, o widget, o atalho e a notificação continuam registrando água. As outras entram por "Outra bebida ou quantidade", junto da quantidade e da hora.
- Na lista do dia, cada bebida tem seu ícone, e as que não são água mostram o nome. Desfazer traz de volta a mesma bebida.
- Só a água vai para o Health Connect, que guarda água bebida. É também o que a tela de privacidade promete.

## Como funciona

- `DrinkKind` fica em `DrinkEntry`. No banco, a versão 2 ganha a coluna `kind`, e os registros antigos viram água.
- Um tipo desconhecido é lido como água, para um banco mais novo não quebrar o app.
