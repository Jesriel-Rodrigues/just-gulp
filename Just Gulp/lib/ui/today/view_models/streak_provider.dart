import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../achievements/view_models/achievements_view_model.dart';

/// Days in a row on the goal, up to today. While today is below the goal it is
/// left out, instead of ending the streak.
final streakProvider = Provider<int>(
  (ref) => ref.watch(achievementsProvider).value?.record.streak.current ?? 0,
);
