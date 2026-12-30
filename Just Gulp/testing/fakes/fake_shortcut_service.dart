import 'package:just_gulp/data/services/shortcut_service.dart';

class FakeShortcutService implements ShortcutService {
  void Function(int amountMl)? onDrink;
  final List<String> labels = [];

  /// The amount of the shortcut that opened the app.
  int? opensWith;

  @override
  Future<void> init(void Function(int amountMl) onDrink) async {
    this.onDrink = onDrink;
    if (opensWith case final amount?) onDrink(amount);
  }

  @override
  Future<void> showDrink(int amountMl, String label) async => labels.add(label);
}
