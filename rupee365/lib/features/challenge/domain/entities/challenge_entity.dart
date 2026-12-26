import '../../../../shared/enums/challenge_status.dart';

/// Immutable domain entity representing a savings challenge.
class ChallengeEntity {
  const ChallengeEntity({
    required this.id,
    required this.name,
    required this.challengeLength,
    required this.currencyCode,
    required this.targetAmount,
    required this.startDate,
    required this.createdAt,
    required this.completedAt,
    required this.status,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final int id;
  final String name;
  final int challengeLength;
  final String currencyCode;
  final int targetAmount;

  /// Null until the user completes their first savings selection.
  final DateTime? startDate;
  final DateTime createdAt;
  final DateTime? completedAt;
  final ChallengeStatus status;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  bool get isNotStarted => status == ChallengeStatus.notStarted;
  bool get isActive => status == ChallengeStatus.active;
  bool get isCompleted => status == ChallengeStatus.completed;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChallengeEntity &&
            other.id == id &&
            other.name == name &&
            other.challengeLength == challengeLength &&
            other.currencyCode == currencyCode &&
            other.targetAmount == targetAmount &&
            other.startDate == startDate &&
            other.createdAt == createdAt &&
            other.completedAt == completedAt &&
            other.status == status &&
            other.reminderEnabled == reminderEnabled &&
            other.reminderHour == reminderHour &&
            other.reminderMinute == reminderMinute);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    challengeLength,
    currencyCode,
    targetAmount,
    startDate,
    createdAt,
    completedAt,
    status,
    reminderEnabled,
    reminderHour,
    reminderMinute,
  );
}
