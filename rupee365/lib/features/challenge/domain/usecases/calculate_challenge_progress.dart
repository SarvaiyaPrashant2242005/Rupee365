import '../../../../core/extensions/datetime_extensions.dart';
import '../../../savings/domain/entities/saving_entry_entity.dart';
import '../entities/challenge_summary.dart';

/// Domain calculation engine for savings challenges.
///
/// Guarantees integer arithmetic for all monetary totals and safely handles
/// zero values, empty challenges, and completed states.
abstract final class CalculateChallengeProgress {
  /// Formula: Target = N * (N + 1) / 2
  static int calculateTotalTarget(int challengeLength) {
    if (challengeLength <= 0) return 0;
    return (challengeLength * (challengeLength + 1)) ~/ 2;
  }

  /// Generates all challenge numbers from 1 through [challengeLength].
  static List<int> generateNumbers(int challengeLength) {
    if (challengeLength <= 0) return const [];
    return List<int>.generate(challengeLength, (index) => index + 1);
  }

  /// Calculates `(currentStreak, longestStreak)` from unique local saving dates.
  ///
  /// - Multiple entries on the same calendar day count as 1 streak day.
  /// - If the latest save is today or yesterday, the streak remains active.
  /// - If the latest save is 2+ days ago, `currentStreak` resets to 0 while
  ///   `longestStreak` preserves the best historical run.
  static ({int current, int longest}) calculateStreaks({
    required Iterable<DateTime> savedDates,
    DateTime? now,
  }) {
    final uniqueDays = savedDates.map((d) => d.dateOnly).toSet();
    if (uniqueDays.isEmpty) {
      return (current: 0, longest: 0);
    }

    // Use UTC-normalized day indices so DST transitions never produce 23/25h diffs.
    int toDayIndex(DateTime date) =>
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;

    final sortedDayIndices = uniqueDays.map(toDayIndex).toList()..sort();

    // Compute longest consecutive run.
    var longest = 1;
    var run = 1;
    for (var i = 1; i < sortedDayIndices.length; i++) {
      if (sortedDayIndices[i] == sortedDayIndices[i - 1] + 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }

    // Compute active current streak ending today or yesterday.
    final todayIndex = toDayIndex((now ?? DateTime.now()).dateOnly);
    final daySet = sortedDayIndices.toSet();
    int startIndex;
    if (daySet.contains(todayIndex)) {
      startIndex = todayIndex;
    } else if (daySet.contains(todayIndex - 1)) {
      startIndex = todayIndex - 1;
    } else {
      return (current: 0, longest: longest);
    }

    var current = 0;
    while (daySet.contains(startIndex - current)) {
      current++;
    }

    return (current: current, longest: longest);
  }

  /// Computes a complete [ChallengeSummary] directly from saved entries.
  static ChallengeSummary compute({
    required int challengeLength,
    required List<SavingEntryEntity> entries,
    DateTime? now,
  }) {
    final safeLength = challengeLength < 0 ? 0 : challengeLength;
    final totalTarget = calculateTotalTarget(safeLength);

    if (safeLength == 0 || totalTarget == 0) {
      return const ChallengeSummary.empty(totalTarget: 0, length: 0);
    }

    // Guard against unexpected duplicates if an unvalidated list is passed.
    final seenNumbers = <int>{};
    final validSavedDates = <DateTime>[];
    var currentSavings = 0;
    var hasSavedToday = false;
    final referenceDate = now ?? DateTime.now();

    for (final entry in entries) {
      if (entry.selectedNumber < 1 || entry.selectedNumber > safeLength) {
        continue;
      }
      if (seenNumbers.add(entry.selectedNumber)) {
        currentSavings += entry.selectedNumber;
        validSavedDates.add(entry.savedAt);
        if (entry.savedAt.isSameLocalDay(referenceDate)) {
          hasSavedToday = true;
        }
      }
    }

    final completedEntries = seenNumbers.length;
    final remainingEntries = (safeLength - completedEntries).clamp(
      0,
      safeLength,
    );
    final remainingSavings = (totalTarget - currentSavings).clamp(
      0,
      totalTarget,
    );
    final rawPercentage = (currentSavings / totalTarget) * 100.0;
    final progressPercentage = rawPercentage.clamp(0.0, 100.0);
    final isCompleted = completedEntries >= safeLength;
    final streaks = calculateStreaks(
      savedDates: validSavedDates,
      now: referenceDate,
    );

    return ChallengeSummary(
      totalTarget: totalTarget,
      currentSavings: currentSavings,
      remainingSavings: remainingSavings,
      completedEntries: completedEntries,
      remainingEntries: remainingEntries,
      progressPercentage: progressPercentage,
      isCompleted: isCompleted,
      hasSavedToday: hasSavedToday,
      currentStreak: streaks.current,
      longestStreak: streaks.longest,
    );
  }
}
