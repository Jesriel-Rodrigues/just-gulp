String _two(int value) => value.toString().padLeft(2, '0');

String formatTime(DateTime time) => '${_two(time.hour)}:${_two(time.minute)}';

/// Formats minutes since midnight, such as 480 as `08:00`.
String formatMinutes(int minutes) =>
    '${_two(minutes ~/ 60)}:${_two(minutes % 60)}';
