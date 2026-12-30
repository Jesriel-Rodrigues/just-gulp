import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../notifications/reminder_sync.dart';
import '../../core/report_failure.dart';

enum SaveResult { saved, invalid, failed }

final settingsViewModelProvider =
    AsyncNotifierProvider<SettingsViewModel, ReminderSettings>(
      SettingsViewModel.new,
    );

class SettingsViewModel extends AsyncNotifier<ReminderSettings> {
  @override
  Future<ReminderSettings> build() =>
      ref.watch(settingsRepositoryProvider).load();

  /// Keeps the current settings when [next] is not valid or cannot be saved.
  Future<SaveResult> updateSettings(ReminderSettings next) async {
    if (!next.isValid) return SaveResult.invalid;
    state = AsyncData(next);
    try {
      await ref.read(reminderSyncProvider).saveSettings(next);
      return SaveResult.saved;
    } catch (error, stack) {
      reportFailure(error, stack);
      // Shows what is really stored, whichever step failed.
      ref.invalidateSelf();
      return SaveResult.failed;
    }
  }
}
