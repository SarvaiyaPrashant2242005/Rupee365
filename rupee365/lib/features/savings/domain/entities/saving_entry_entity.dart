import '../../../../core/constants/app_constants.dart';

/// Immutable domain entity representing a single saved number record.
class SavingEntryEntity {
  const SavingEntryEntity({
    required this.id,
    required this.challengeId,
    required this.selectedNumber,
    required this.savedAt,
    required this.createdAt,
  });

  final int id;
  final int challengeId;
  final int selectedNumber;
  final DateTime savedAt;
  final DateTime createdAt;

  /// Whether this entry is still within the 18-hour undo window.
  bool canUndo({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return reference.difference(createdAt) < AppConstants.undoWindow;
  }

  /// Remaining time before this entry is permanently locked.
  Duration remainingUndoTime({DateTime? now}) {
    final reference = now ?? DateTime.now();
    final elapsed = reference.difference(createdAt);
    final remaining = AppConstants.undoWindow - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SavingEntryEntity &&
            other.id == id &&
            other.challengeId == challengeId &&
            other.selectedNumber == selectedNumber &&
            other.savedAt == savedAt &&
            other.createdAt == createdAt);
  }

  @override
  int get hashCode =>
      Object.hash(id, challengeId, selectedNumber, savedAt, createdAt);
}
