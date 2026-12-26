import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/validators.dart';
import '../entities/challenge_entity.dart';
import '../repositories/challenge_repository.dart';

class CreateChallengeUseCase {
  const CreateChallengeUseCase(this._repository);

  final ChallengeRepository _repository;

  Future<ChallengeEntity> call({
    required String name,
    required int challengeLength,
    required String currencyCode,
    required bool reminderEnabled,
    required int reminderHour,
    required int reminderMinute,
  }) {
    final nameError = Validators.validateChallengeName(name);
    if (nameError != null) {
      throw ValidationException(nameError);
    }

    final lengthError = Validators.validateChallengeLength(
      challengeLength.toString(),
    );
    if (lengthError != null) {
      throw ValidationException(lengthError);
    }

    return _repository.createChallenge(
      CreateChallengeParams(
        name: name.trim(),
        challengeLength: challengeLength,
        currencyCode: currencyCode,
        reminderEnabled: reminderEnabled,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      ),
    );
  }
}
