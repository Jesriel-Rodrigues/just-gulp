import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/providers.dart';
import '../../config/texts_provider.dart';
import '../../data/repositories/measure_switch.dart';
import '../../domain/models/app_preferences.dart';
import '../../l10n/language.dart';
import 'report_failure.dart';

final preferencesProvider =
    AsyncNotifierProvider<PreferencesViewModel, AppPreferences>(
      PreferencesViewModel.new,
    );

class PreferencesViewModel extends AsyncNotifier<AppPreferences> {
  @override
  Future<AppPreferences> build() => loadPreferences(
    ref.watch(preferencesRepositoryProvider),
    ref.watch(settingsRepositoryProvider),
    ref.watch(phoneLocalesProvider),
  );

  /// Returns false, going back to what is stored, when saving fails.
  Future<bool> save(AppPreferences next) async {
    final repository = ref.read(preferencesRepositoryProvider);
    final measure = measureFor(next, ref.read(phoneLocalesProvider));
    try {
      if (next.amountsIn == measure) {
        state = AsyncData(next);
        await repository.save(next);
      } else {
        // Shown only once the amounts match it.
        state = AsyncData(
          await switchMeasure(
            next,
            measure,
            repository,
            ref.read(settingsRepositoryProvider),
          ),
        );
      }
      return true;
    } catch (error, stack) {
      reportFailure(error, stack);
      ref.invalidateSelf();
      return false;
    }
  }
}
