import 'package:flutter_test/flutter_test.dart';
import 'package:just_gulp/data/services/shortcut_service.dart';
import 'package:quick_actions_platform_interface/quick_actions_platform_interface.dart';

/// Android delivers the action that opened the app twice.
class _TwiceOnLaunch extends QuickActionsPlatform {
  late QuickActionHandler handler;

  @override
  Future<void> initialize(QuickActionHandler handler) async {
    this.handler = handler;
    handler('drink:200');
    await Future<void>.delayed(Duration.zero);
    handler('drink:200');
  }
}

void main() {
  test('the action that opened the app counts once', () async {
    final platform = _TwiceOnLaunch();
    QuickActionsPlatform.instance = platform;
    final amounts = <int>[];

    await AppIconShortcutService().init(amounts.add);
    expect(amounts, [200]);

    platform.handler('drink:200');
    platform.handler('drink:350');
    platform.handler('other');
    expect(amounts, [200, 200, 350]);
  });
}
