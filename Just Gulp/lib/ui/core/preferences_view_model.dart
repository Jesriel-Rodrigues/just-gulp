import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/providers.dart';
import '../../domain/models/app_preferences.dart';
import 'report_failure.dart';

final preferencesProvider =
    AsyncNotifierProvider<PreferencesViewModel, AppPreferences>(
      PreferencesViewModel.new,
      // The notices and settings wait for the preferences, and go on without
      // them when they cannot be read. Retrying would take half a minute.
      retry: (_, _) => null,
    );

class PreferencesViewModel extends AsyncNotifier<AppPreferences> {
  @override
  Future<AppPreferences> build() =>
      ref.watch(preferencesRepositoryProvider).load();

  /// Returns false, going back to what is stored, when saving fails.
  Future<bool> save(AppPreferences next) async {
    state = AsyncData(next);
    try {
      await ref.read(preferencesRepositoryProvider).save(next);
      return true;
    } catch (error, stack) {
      reportFailure(error, stack);
      ref.invalidateSelf();
      return false;
    }
  }
}
