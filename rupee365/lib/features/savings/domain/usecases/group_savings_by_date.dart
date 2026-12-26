import '../../../../core/extensions/datetime_extensions.dart';
import '../entities/daily_savings_group.dart';
import '../entities/saving_entry_entity.dart';

/// Groups saving entries by their local calendar date (newest date first).
abstract final class GroupSavingsByDate {
  static List<DailySavingsGroup> call(List<SavingEntryEntity> entries) {
    if (entries.isEmpty) return const [];

    final grouped = <DateTime, List<SavingEntryEntity>>{};
    for (final entry in entries) {
      final dayKey = entry.savedAt.dateOnly;
      grouped.putIfAbsent(dayKey, () => <SavingEntryEntity>[]).add(entry);
    }

    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return sortedDates
        .map((date) {
          final dayEntries = grouped[date]!
            ..sort((a, b) => a.selectedNumber.compareTo(b.selectedNumber));
          final total = dayEntries.fold<int>(
            0,
            (sum, entry) => sum + entry.selectedNumber,
          );
          return DailySavingsGroup(
            date: date,
            entries: List<SavingEntryEntity>.unmodifiable(dayEntries),
            totalAmount: total,
          );
        })
        .toList(growable: false);
  }
}
