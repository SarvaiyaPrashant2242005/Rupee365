import '../repositories/savings_repository.dart';

class SaveSelectedNumbersUseCase {
  const SaveSelectedNumbersUseCase(this._repository);

  final SavingsRepository _repository;

  Future<SaveSelectionResult> call({
    required int challengeId,
    required List<int> numbers,
    DateTime? savedAt,
  }) {
    return _repository.saveSelectedNumbers(
      challengeId: challengeId,
      numbers: numbers,
      savedAt: savedAt,
    );
  }
}
