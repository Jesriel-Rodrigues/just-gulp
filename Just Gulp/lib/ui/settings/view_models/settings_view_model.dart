import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../notifications/reminder_sync.dart';

final settingsViewModelProvider =
    AsyncNotifierProvider<SettingsViewModel, ReminderSettings>(
      SettingsViewModel.new,
    );

class SettingsViewModel extends AsyncNotifier<ReminderSettings> {
  @override
  Future<ReminderSettings> build() =>
      ref.watch(settingsRepositoryProvider).load();

  /// Returns false, keeping the current settings, when [next] is not valid.
  Future<bool> updateSettings(ReminderSettings next) async {
    if (!next.isValid) return false;
    state = AsyncData(next);
    await ref.read(reminderSyncProvider).saveSettings(next);
    return true;
  }
}
