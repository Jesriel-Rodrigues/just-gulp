import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../notifications/reminder_sync.dart';
import '../../core/preferences_view_model.dart';
import '../../core/report_failure.dart';

enum SaveResult {
  saved,

  /// The settings were saved, but the notices still use the old ones.
  noticesFailed,
  invalid,
  failed,
}

final settingsViewModelProvider =
    AsyncNotifierProvider<SettingsViewModel, ReminderSettings>(
      SettingsViewModel.new,
    );

class SettingsViewModel extends AsyncNotifier<ReminderSettings> {
  @override
  Future<ReminderSettings> build() async {
    final repository = ref.watch(settingsRepositoryProvider);
    try {
      // Switching the measure changes some of the amounts stored here.
      await ref.watch(
        preferencesProvider.selectAsync((preferences) => preferences.amountsIn),
      );
    } catch (_) {
      // The settings do not depend on the preferences being readable.
    }
    return repository.load();
  }

  /// Keeps the current settings when [next] is not valid or cannot be saved.
  Future<SaveResult> updateSettings(ReminderSettings next) async {
    if (!next.isValid) return SaveResult.invalid;
    state = AsyncData(next);
    try {
      return await ref.read(reminderSyncProvider).saveSettings(next)
          ? SaveResult.saved
          : SaveResult.noticesFailed;
    } catch (error, stack) {
      reportFailure(error, stack);
      // Shows what is really stored.
      ref.invalidateSelf();
      return SaveResult.failed;
    }
  }
}
