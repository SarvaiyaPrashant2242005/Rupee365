import '../repositories/challenge_repository.dart';

class UpdateChallengeReminderUseCase {
  const UpdateChallengeReminderUseCase(this._repository);

  final ChallengeRepository _repository;

  Future<void> call({
    required int challengeId,
    required bool enabled,
    required int hour,
    required int minute,
  }) {
    return _repository.updateChallengeReminder(
      challengeId: challengeId,
      enabled: enabled,
      hour: hour,
      minute: minute,
    );
  }
}
