import 'package:material_ui/material_ui.dart';

/// Asks for a time, in minutes since midnight.
Future<int?> showMinutesPicker(BuildContext context, int current) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    initialEntryMode: TimePickerEntryMode.input,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  return time == null ? null : time.hour * 60 + time.minute;
}
