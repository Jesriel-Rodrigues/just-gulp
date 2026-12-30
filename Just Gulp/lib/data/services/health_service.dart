import 'package:health/health.dart';

enum HealthAccess {
  granted,
  denied,

  /// Android 13 and older need the Health Connect app from the store.
  notInstalled,
  unavailable,
}

/// The health data shared between apps on the phone.
abstract interface class HealthService {
  /// Asks for the permission when it was not given yet.
  Future<HealthAccess> connect();

  Future<bool> isAllowed();

  Future<void> openStore();

  /// [id] is used to delete the record later.
  Future<void> addWater(String id, int amountMl, DateTime at);

  Future<void> deleteWater(String id);
}

class HealthConnectService implements HealthService {
  static const _types = [HealthDataType.WATER];
  static const _access = [HealthDataAccess.WRITE];

  final _health = Health();

  @override
  Future<HealthAccess> connect() async {
    switch (await _health.getHealthConnectSdkStatus()) {
      case HealthConnectSdkStatus.sdkAvailable:
        final granted = await _health.requestAuthorization(
          _types,
          permissions: _access,
        );
        return granted ? HealthAccess.granted : HealthAccess.denied;
      case HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired:
        return HealthAccess.notInstalled;
      case HealthConnectSdkStatus.sdkUnavailable || null:
        return HealthAccess.unavailable;
    }
  }

  @override
  Future<bool> isAllowed() async =>
      await _health.getHealthConnectSdkStatus() ==
          HealthConnectSdkStatus.sdkAvailable &&
      (await _health.hasPermissions(_types, permissions: _access) ?? false);

  @override
  Future<void> openStore() => _health.installHealthConnect();

  @override
  Future<void> addWater(String id, int amountMl, DateTime at) async {
    final saved = await _health.writeHealthData(
      value: amountMl / 1000,
      type: HealthDataType.WATER,
      // A drink needs some duration there, and cannot end in the future.
      startTime: at.subtract(const Duration(seconds: 1)),
      endTime: at,
      clientRecordId: id,
      // Without a version the plugin leaves the id out, and nothing can delete
      // the record later.
      clientRecordVersion: 1,
      recordingMethod: RecordingMethod.manual,
    );
    if (!saved) throw StateError('Health Connect did not save the water');
  }

  @override
  Future<void> deleteWater(String id) async {
    final deleted = await _health.deleteByClientRecordId(
      dataTypeKey: HealthDataType.WATER,
      clientRecordId: id,
    );
    if (!deleted) throw StateError('Health Connect did not delete the water');
  }
}
