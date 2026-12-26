import '../repositories/challenge_repository.dart';

class DeleteChallengeUseCase {
  const DeleteChallengeUseCase(this._repository);

  final ChallengeRepository _repository;

  Future<void> call(int challengeId) =>
      _repository.deleteChallenge(challengeId);
}
