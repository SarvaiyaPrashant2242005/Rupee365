/// Dynamically calculated summary for a challenge.
/// All monetary values are integers to eliminate floating-point errors.
class ChallengeSummary {
  const ChallengeSummary({
    required this.totalTarget,
    required this.currentSavings,
    required this.remainingSavings,
    required this.completedEntries,
    required this.remainingEntries,
    required this.progressPercentage,
    required this.isCompleted,
    required this.hasSavedToday,
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  const ChallengeSummary.empty({required int totalTarget, required int length})
    : this(
        totalTarget: totalTarget,
        currentSavings: 0,
        remainingSavings: totalTarget,
        completedEntries: 0,
        remainingEntries: length,
        progressPercentage: 0,
        isCompleted: false,
        hasSavedToday: false,
        currentStreak: 0,
        longestStreak: 0,
      );

  final int totalTarget;
  final int currentSavings;
  final int remainingSavings;
  final int completedEntries;
  final int remainingEntries;

  /// Progress percentage in the range [0, 100].
  final double progressPercentage;
  final bool isCompleted;
  final bool hasSavedToday;

  /// Consecutive local calendar days with >= 1 saving ending today or yesterday.
  final int currentStreak;

  /// Longest consecutive local calendar day run recorded in this challenge.
  final int longestStreak;

  /// Progress ratio in the range [0, 1] for progress indicators.
  double get progressFraction => (progressPercentage / 100).clamp(0.0, 1.0);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChallengeSummary &&
            other.totalTarget == totalTarget &&
            other.currentSavings == currentSavings &&
            other.remainingSavings == remainingSavings &&
            other.completedEntries == completedEntries &&
            other.remainingEntries == remainingEntries &&
            other.progressPercentage == progressPercentage &&
            other.isCompleted == isCompleted &&
            other.hasSavedToday == hasSavedToday &&
            other.currentStreak == currentStreak &&
            other.longestStreak == longestStreak);
  }

  @override
  int get hashCode => Object.hash(
    totalTarget,
    currentSavings,
    remainingSavings,
    completedEntries,
    remainingEntries,
    progressPercentage,
    isCompleted,
    hasSavedToday,
    currentStreak,
    longestStreak,
  );
}
