import 'package:just_gulp/data/services/home_widget_service.dart';

class FakeHomeWidgetService implements HomeWidgetService {
  WidgetContent? shown;
  bool failing = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> show(WidgetContent content) async {
    if (failing) throw StateError('no widget');
    shown = content;
  }
}
