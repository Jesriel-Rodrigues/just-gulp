import 'package:material_ui/material_ui.dart';

/// Replaces any message on screen, so the newest one never waits in line.
void showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  SnackBarAction? action,
}) {
  messenger.clearSnackBars();
  _show(messenger, text, action);
  // They come back after it, as they were not read to the end.
  for (final news in _unreadOf(messenger)) {
    _showNews(messenger, news);
  }
}

/// Waits for the message on screen, and comes back when another replaces it.
void showNews(
  ScaffoldMessengerState messenger,
  String text, {
  required String actionLabel,
  required VoidCallback onAction,
}) {
  final news = (
    text: text,
    action: SnackBarAction(
      label: actionLabel,
      onPressed: () {
        // Whoever goes to see one sees all of them.
        _unreadOf(messenger).clear();
        messenger.clearSnackBars();
        onAction();
      },
    ),
  );
  _unreadOf(messenger).add(news);
  _showNews(messenger, news);
}

typedef _News = ({String text, SnackBarAction action});

final _unread = Expando<List<_News>>();

List<_News> _unreadOf(ScaffoldMessengerState messenger) =>
    _unread[messenger] ??= [];

void _showNews(ScaffoldMessengerState messenger, _News news) =>
    _show(messenger, news.text, news.action).closed.then((reason) {
      if (reason != SnackBarClosedReason.hide) {
        _unreadOf(messenger).remove(news);
      }
    });

ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _show(
  ScaffoldMessengerState messenger,
  String text,
  SnackBarAction? action,
) => messenger.showSnackBar(
  SnackBar(
    content: Text(text),
    action: action,
    duration: const Duration(seconds: 6),
    persist: false,
  ),
);
