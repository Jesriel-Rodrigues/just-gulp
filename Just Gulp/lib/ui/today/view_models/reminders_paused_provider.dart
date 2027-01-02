import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/providers.dart';
import '../../settings/view_models/settings_view_model.dart';
import 'today_view_model.dart';

final remindersPausedProvider = Provider.autoDispose<bool>((ref) {
  // Checked again when the app comes back, as the day may have changed.
  ref.watch(todayViewModelProvider);
  final settings = ref.watch(settingsViewModelProvider).value;
  return settings != null &&
      settings.enabled &&
      settings.isPausedAt(ref.read(clockProvider)());
});
