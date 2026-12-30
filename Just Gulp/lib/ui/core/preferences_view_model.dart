import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/providers.dart';
import '../../domain/models/app_preferences.dart';

final preferencesProvider =
    AsyncNotifierProvider<PreferencesViewModel, AppPreferences>(
      PreferencesViewModel.new,
    );

class PreferencesViewModel extends AsyncNotifier<AppPreferences> {
  @override
  Future<AppPreferences> build() =>
      ref.watch(preferencesRepositoryProvider).load();

  Future<void> save(AppPreferences next) async {
    state = AsyncData(next);
    await ref.read(preferencesRepositoryProvider).save(next);
  }
}
