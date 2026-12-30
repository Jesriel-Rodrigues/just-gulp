import 'package:quick_actions/quick_actions.dart';

/// The menu shown when the app icon is held.
abstract interface class ShortcutService {
  /// [onDrink] gets the amount the shortcut was showing.
  Future<void> init(void Function(int amountMl) onDrink);

  Future<void> showDrink(int amountMl, String label);
}

class AppIconShortcutService implements ShortcutService {
  static const _drink = 'drink:';

  final _actions = const QuickActions();

  @override
  Future<void> init(void Function(int amountMl) onDrink) async {
    // The plugin delivers the action that opened the app twice on Android.
    var starting = true;
    var handled = false;
    await _actions.initialize((type) {
      if (starting && handled) return;
      handled = true;
      final amount = type.startsWith(_drink)
          ? int.tryParse(type.substring(_drink.length))
          : null;
      if (amount != null) onDrink(amount);
    });
    starting = false;
  }

  @override
  Future<void> showDrink(int amountMl, String label) =>
      _actions.setShortcutItems([
        ShortcutItem(
          type: '$_drink$amountMl',
          localizedTitle: label,
          icon: 'ic_shortcut_drink',
        ),
      ]);
}
