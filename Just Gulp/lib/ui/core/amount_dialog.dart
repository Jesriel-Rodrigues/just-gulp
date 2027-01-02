import 'package:material_ui/material_ui.dart';

import '../../domain/models/drink_entry.dart';
import '../../domain/reminder_schedule.dart';
import '../../domain/volume.dart';
import '../../l10n/app_texts.dart';
import 'drink_kind.dart';
import 'pressable.dart';
import 'time_format.dart';
import 'time_picker.dart';

typedef DrinkInput = ({int amountMl, DateTime? at, DrinkKind kind});

/// Asks for a drink, its amount and when it was drunk. A null time means now.
Future<DrinkInput?> showDrinkDialog(
  BuildContext context,
  DateTime Function() clock,
) => showDialog<DrinkInput>(
  context: context,
  builder: (_) => _AmountDialog(title: context.l10n.whatYouDrank, clock: clock),
);

/// Asks for an amount and returns it in ml, or null when cancelled.
Future<int?> showAmountDialog(
  BuildContext context, {
  int? initialMl,
  String? title,
}) async {
  final input = await showDialog<DrinkInput>(
    context: context,
    builder: (_) => _AmountDialog(title: title, initialMl: initialMl),
  );
  return input?.amountMl;
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({this.title, this.initialMl, this.clock});

  /// Just "amount" when not given.
  final String? title;

  /// When set, the dialog also asks for the drink and the time.
  final DateTime Function()? clock;
  final int? initialMl;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _inFluidOunces = context.texts.measure == Measure.fluidOunces;
  late var _unit = _inFluidOunces ? VolumeUnit.fluidOunces : VolumeUnit.ml;
  late final _initialText = switch (widget.initialMl) {
    null => '',
    final ml when _inFluidOunces => formatFluidOunces(
      ml,
      context.texts.decimalSeparator,
    ),
    final ml => '$ml',
  };
  late final _controller = TextEditingController(text: _initialText);
  String? _error;
  DateTime? _at;
  var _kind = DrinkKind.water;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    // An amount left as it was must not be rounded to what the field shows.
    final kept = _inFluidOunces && _controller.text == _initialText
        ? widget.initialMl
        : null;
    final amount = kept ?? parseAmountMl(_controller.text, _unit);
    if (amount == null) {
      setState(
        () => _error = _inFluidOunces
            ? context.l10n.fluidOuncesOutOfRange
            : context.l10n.amountOutOfRange,
      );
    } else {
      Navigator.of(context).pop((amountMl: amount, at: _at, kind: _kind));
    }
  }

  Future<void> _pickTime(DateTime Function() clock) async {
    final current = _at ?? clock();
    final minutes = await showMinutesPicker(
      context,
      current.hour * 60 + current.minute,
    );
    if (minutes == null || !mounted) return;
    // Read again, as minutes may have passed with the dialog open.
    final now = clock();
    final today = atMinutes(now, minutes);
    setState(() {
      // A time still to come can only have been yesterday.
      _at = today.isAfter(now) ? atMinutes(now, minutes, addDays: -1) : today;
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title ?? context.l10n.amount),
    scrollable: true,
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.clock != null) ...[
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 8,
              children: [
                for (final kind in DrinkKind.values)
                  ChoiceChip(
                    avatar: DrinkBadge(kind, size: 24),
                    showCheckmark: false,
                    label: Text(kind.label(context.l10n)),
                    selected: kind == _kind,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (!_inFluidOunces) ...[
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
        ],
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            labelText: switch (_unit) {
              VolumeUnit.ml => context.l10n.inMl,
              VolumeUnit.liters => context.l10n.inLiters,
              VolumeUnit.fluidOunces => context.l10n.inFluidOunces,
            },
            errorText: _error,
          ),
          onSubmitted: (_) => _submit(),
        ),
        if (widget.clock case final clock?) ...[
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text(switch (_at) {
                null => context.l10n.now,
                final at when at.day == clock().day => context.l10n.todayAt(
                  formatTime(at),
                ),
                final at => context.l10n.yesterdayAt(formatTime(at)),
              }),
              onPressed: () => _pickTime(clock),
            ),
          ),
        ],
      ],
    ),
    actions: [
      Pressable(
        onPressed: () => Navigator.of(context).pop(),
        builder: (onPressed) =>
            TextButton(onPressed: onPressed, child: Text(context.l10n.cancel)),
      ),
      Pressable(
        onPressed: _submit,
        builder: (onPressed) =>
            FilledButton(onPressed: onPressed, child: Text(context.l10n.save)),
      ),
    ],
  );
}
