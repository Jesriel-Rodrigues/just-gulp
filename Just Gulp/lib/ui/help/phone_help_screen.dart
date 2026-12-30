import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../l10n/app_texts.dart';

List<({String name, List<String> steps})> _brandsIn(AppLocalizations l10n) => [
  (
    name: l10n.xiaomi,
    steps: [
      l10n.xiaomiStep1,
      l10n.xiaomiStep2,
      l10n.xiaomiStep3,
      l10n.xiaomiStep4,
    ],
  ),
  (
    name: l10n.huawei,
    steps: [l10n.huaweiStep1, l10n.huaweiStep2, l10n.huaweiStep3],
  ),
  (
    name: 'Samsung',
    steps: [l10n.samsungStep1, l10n.samsungStep2, l10n.samsungStep3],
  ),
  (
    name: l10n.otherBrands,
    steps: [l10n.otherBrandsStep1, l10n.otherBrandsStep2],
  ),
];

/// Some brands stop apps in the background, which also stops the reminders.
class PhoneHelpScreen extends StatelessWidget {
  const PhoneHelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.help)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.l10n.noReminders,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(context.l10n.noRemindersText),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final brand in _brandsIn(context.l10n))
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
          Text(context.l10n.menuNamesMayChange),
        ],
      ),
    ),
  );
}
