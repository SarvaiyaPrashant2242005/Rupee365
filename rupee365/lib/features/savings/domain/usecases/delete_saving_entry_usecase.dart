import '../repositories/savings_repository.dart';

class DeleteSavingEntryUseCase {
  const DeleteSavingEntryUseCase(this._repository);

  final SavingsRepository _repository;

  Future<void> call(int entryId) => _repository.deleteSavingEntry(entryId);
}
