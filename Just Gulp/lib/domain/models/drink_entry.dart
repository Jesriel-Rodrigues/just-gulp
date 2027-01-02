import 'package:freezed_annotation/freezed_annotation.dart';

part 'drink_entry.freezed.dart';

/// What was drunk. Stored by name, so none can be renamed.
enum DrinkKind { water, coffee, tea, juice, milk, soda }

@freezed
abstract class DrinkEntry with _$DrinkEntry {
  const factory DrinkEntry({
    required int id,
    required int amountMl,
    required DateTime createdAt,
    @Default(DrinkKind.water) DrinkKind kind,
  }) = _DrinkEntry;
}

int totalOf(Iterable<DrinkEntry> entries) =>
    entries.fold(0, (total, entry) => total + entry.amountMl);
