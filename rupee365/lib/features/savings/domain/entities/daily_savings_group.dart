import 'package:flutter/foundation.dart';

import 'saving_entry_entity.dart';

/// Savings records grouped under a single local calendar date.
class DailySavingsGroup {
  const DailySavingsGroup({
    required this.date,
    required this.entries,
    required this.totalAmount,
  });

  /// Normalized local calendar date (year, month, day).
  final DateTime date;

  /// Entries saved on [date], sorted by selected number ascending.
  final List<SavingEntryEntity> entries;

  /// Exact integer sum of all [selectedNumber] values for [date].
  final int totalAmount;

  int get entryCount => entries.length;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is DailySavingsGroup &&
            other.date == date &&
            other.totalAmount == totalAmount &&
            listEquals(other.entries, entries));
  }

  @override
  int get hashCode => Object.hash(date, totalAmount, Object.hashAll(entries));
}
