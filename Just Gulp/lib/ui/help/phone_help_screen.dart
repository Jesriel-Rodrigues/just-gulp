import 'package:material_ui/material_ui.dart';

const _brands = [
  (
    name: 'Xiaomi, Redmi e POCO',
    steps: [
      'Abra Configurações, Apps e procure "Início automático" (em alguns '
          'modelos fica em Permissões).',
      'Ative o Just Gulp na lista.',
      'Volte em Apps, abra o Just Gulp e toque em "Economia de bateria".',
      'Escolha "Sem restrições".',
    ],
  ),
  (
    name: 'Huawei e Honor',
    steps: [
      'Abra Configurações, Bateria e "Inicialização de aplicativos".',
      'Encontre o Just Gulp e desligue "Gerenciar automaticamente".',
      'Deixe ligadas as três opções que aparecem.',
    ],
  ),
  (
    name: 'Samsung',
    steps: [
      'Abra Configurações, "Assistência do aparelho" e Bateria.',
      'Toque em "Limites de uso em segundo plano".',
      'Abra "Aplicativos nunca suspensos" e adicione o Just Gulp.',
    ],
  ),
  (
    name: 'Outras marcas',
    steps: [
      'Abra Configurações, Apps e Just Gulp.',
      'Toque em Bateria e escolha a opção sem restrições.',
    ],
  ),
];

/// Some brands stop apps in the background, which also stops the reminders.
class PhoneHelpScreen extends StatelessWidget {
  const PhoneHelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ajuda')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Os lembretes não chegam?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Alguns celulares fecham apps para economizar bateria e os avisos '
            'param junto. Escolha a marca do seu para ver como liberar.',
          ),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final brand in _brands)
                  ExpansionTile(
                    title: Text(brand.name),
                    shape: const Border(),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final (index, step) in brand.steps.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 28, child: Text('${index + 1}.')),
                              Expanded(child: Text(step)),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Os nomes podem mudar conforme a versão do celular. Se não achar, '
            'use a busca das Configurações.',
          ),
        ],
      ),
    ),
  );
}
