import 'package:material_ui/material_ui.dart';

/// Replaces any message on screen, so the newest one never waits in line,
/// unless it is the one that [waits].
void showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
  bool waits = false,
}) {
  if (!waits) messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(text),
      action: action,
      duration: const Duration(seconds: 6),
      persist: false,
    ),
  );
}
