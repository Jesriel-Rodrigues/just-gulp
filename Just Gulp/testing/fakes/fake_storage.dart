import 'dart:async';

import 'package:flutter/services.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// The stored preferences, for tests that need the real repositories.
base class FakeStorage extends InMemorySharedPreferencesAsync {
  FakeStorage() : super.empty();

  bool failingReads = false;
  bool failingWrites = false;

  /// Holds reading back, as a slow phone does.
  Completer<void>? slow;

  /// Makes every later read and write of the app go through this one.
  void install() => SharedPreferencesAsyncPlatform.instance = this;

  @override
  Future<String?> getString(
    String key,
    SharedPreferencesOptions options,
  ) async {
    await slow?.future;
    // What Android sends. Riverpod would retry it, unlike an Error.
    if (failingReads) throw PlatformException(code: 'corrupted');
    return super.getString(key, options);
  }

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) {
    if (failingWrites) throw StateError('disk full');
    return super.setString(key, value, options);
  }
}
