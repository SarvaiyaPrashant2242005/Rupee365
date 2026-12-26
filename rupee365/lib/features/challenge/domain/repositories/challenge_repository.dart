import '../entities/challenge_entity.dart';

/// Input parameters to create a new savings challenge.
class CreateChallengeParams {
  const CreateChallengeParams({
    required this.name,
    required this.challengeLength,
    required this.currencyCode,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final String name;
  final int challengeLength;
  final String currencyCode;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
}

abstract interface class ChallengeRepository {
  Stream<List<ChallengeEntity>> watchAllChallenges();
  Stream<ChallengeEntity?> watchChallengeById(int id);
  Future<List<ChallengeEntity>> getAllChallenges();
  Future<ChallengeEntity?> getChallengeById(int id);
  Future<ChallengeEntity> createChallenge(CreateChallengeParams params);
  Future<void> updateChallengeReminder({
    required int challengeId,
    required bool enabled,
    required int hour,
    required int minute,
  });
  Future<void> deleteChallenge(int challengeId);
}
