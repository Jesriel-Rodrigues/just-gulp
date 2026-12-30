import 'package:freezed_annotation/freezed_annotation.dart';

part 'drink_entry.freezed.dart';

@freezed
abstract class DrinkEntry with _$DrinkEntry {
  const factory DrinkEntry({
    required int id,
    required int amountMl,
    required DateTime createdAt,
  }) = _DrinkEntry;
}

int totalOf(Iterable<DrinkEntry> entries) =>
    entries.fold(0, (total, entry) => total + entry.amountMl);
