import 'package:material_ui/material_ui.dart';

import '../../domain/volume.dart';
import 'pressable.dart';

/// Asks for an amount and returns it in ml, or null when cancelled.
Future<int?> showAmountDialog(
  BuildContext context, {
  int? initialMl,
  String title = 'Quantidade',
}) => showDialog<int>(
  context: context,
  builder: (_) => _AmountDialog(title: title, initialMl: initialMl),
);

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title, this.initialMl});

  final String title;
  final int? initialMl;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _controller = TextEditingController(
    text: widget.initialMl?.toString(),
  );
  var _unit = VolumeUnit.ml;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = parseAmountMl(_controller.text, _unit);
    if (amount == null) {
      setState(() => _error = 'Informe de 1 ml a 5 L');
    } else {
      Navigator.of(context).pop(amount);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedButton<VolumeUnit>(
          segments: const [
            ButtonSegment(value: VolumeUnit.ml, label: Text('ml')),
            ButtonSegment(value: VolumeUnit.liters, label: Text('L')),
          ],
          selected: {_unit},
          onSelectionChanged: (selection) => setState(() {
            _unit = selection.single;
            _error = null;
          }),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: _unit == VolumeUnit.ml ? 'Em ml' : 'Em litros',
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
      ],
    ),
    actions: [
      Pressable(
        onPressed: () => Navigator.of(context).pop(),
        builder: (onPressed) =>
            TextButton(onPressed: onPressed, child: const Text('Cancelar')),
      ),
      Pressable(
        onPressed: _submit,
        builder: (onPressed) =>
            FilledButton(onPressed: onPressed, child: const Text('Salvar')),
      ),
    ],
  );
}
