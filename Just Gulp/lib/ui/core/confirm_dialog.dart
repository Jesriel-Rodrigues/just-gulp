import 'package:material_ui/material_ui.dart';

import '../../l10n/app_texts.dart';
import 'pressable.dart';

/// Asks whether to log [amountMl].
Future<bool> confirmAmount(BuildContext context, int amountMl) => confirm(
  context,
  title: context.l10n.askLog(context.texts.volume(amountMl)),
  action: context.l10n.confirm,
);

/// Asks a yes or no question. Dismissing the dialog counts as no.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        actions: [
          Pressable(
            onPressed: () => Navigator.of(context).pop(false),
            builder: (onPressed) => TextButton(
              onPressed: onPressed,
              child: Text(context.l10n.cancel),
            ),
          ),
          Pressable(
            onPressed: () => Navigator.of(context).pop(true),
            builder: (onPressed) =>
                FilledButton(onPressed: onPressed, child: Text(action)),
          ),
        ],
      ),
    ) ??
    false;
