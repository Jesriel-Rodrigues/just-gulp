import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'drink_record_provider.dart';

/// Days in a row on the goal, up to today. While today is below the goal it is
/// left out, instead of ending the streak.
final streakProvider = Provider<int>(
  (ref) => ref.watch(drinkRecordProvider).value?.streak.current ?? 0,
);
