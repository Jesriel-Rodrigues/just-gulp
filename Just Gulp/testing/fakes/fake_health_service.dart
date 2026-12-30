import 'dart:async';

import 'package:just_gulp/data/services/health_service.dart';

class FakeHealthService implements HealthService {
  HealthAccess access = HealthAccess.granted;
  bool failing = false;
  int storeOpened = 0;

  /// Holds the next drink back, as a slow Health Connect does.
  Completer<void>? slow;
  final Map<String, int> water = {};

  @override
  Future<HealthAccess> connect() async => access;

  @override
  Future<bool> isAllowed() async => access == HealthAccess.granted;

  @override
  Future<void> openStore() async => storeOpened++;

  @override
  Future<void> addWater(String id, int amountMl, DateTime at) async {
    if (failing) throw StateError('no permission');
    await slow?.future;
    water[id] = amountMl;
  }

  @override
  Future<void> deleteWater(String id) async {
    if (failing) throw StateError('no permission');
    water.remove(id);
  }
}
