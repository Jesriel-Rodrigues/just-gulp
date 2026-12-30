import 'package:material_ui/material_ui.dart';

import '../../domain/volume.dart';
import 'pressable.dart';

/// Asks whether to log [amountMl]. Dismissing the dialog counts as no.
Future<bool> confirmAmount(BuildContext context, int amountMl) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Registrar ${formatVolume(amountMl)}?'),
        actions: [
          Pressable(
            onPressed: () => Navigator.of(context).pop(false),
            builder: (onPressed) =>
                TextButton(onPressed: onPressed, child: const Text('Cancelar')),
          ),
          Pressable(
            onPressed: () => Navigator.of(context).pop(true),
            builder: (onPressed) => FilledButton(
              onPressed: onPressed,
              child: const Text('Confirmar'),
            ),
          ),
        ],
      ),
    ) ??
    false;
