import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../../config/texts_provider.dart';
import '../../../domain/models/reminder_settings.dart';
import '../../../notifications/reminder_sync.dart';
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
  Future<ReminderSettings> build() =>
      ref.watch(settingsRepositoryProvider).load();

  /// Keeps the current settings when [settings] is not valid or cannot be saved.
  Future<SaveResult> updateSettings(ReminderSettings settings) async {
    // A dialog may have been open since before the measure changed.
    final next = settings.copyWith(measure: ref.read(measureProvider));
    if (!next.isValid) return SaveResult.invalid;
    state = AsyncData(next);
    try {
      final repository = ref.read(settingsRepositoryProvider);
      final noticesUpdated = await ref
          .read(reminderSyncProvider)
          .saveSettings(next);
      if (ref.mounted && repository != ref.read(settingsRepositoryProvider)) {
        // The measure changed meanwhile, and with it the starting amounts.
        ref.invalidateSelf();
      }
      return noticesUpdated ? SaveResult.saved : SaveResult.noticesFailed;
    } catch (error, stack) {
      reportFailure(error, stack);
      // Shows what is really stored.
      ref.invalidateSelf();
      return SaveResult.failed;
    }
  }
}
