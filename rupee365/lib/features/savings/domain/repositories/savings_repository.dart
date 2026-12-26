import '../entities/saving_entry_entity.dart';

/// Outcome of a transactional save operation.
class SaveSelectionResult {
  const SaveSelectionResult({
    required this.savedEntries,
    required this.didStartChallenge,
    required this.didCompleteChallenge,
  });

  final List<SavingEntryEntity> savedEntries;
  final bool didStartChallenge;
  final bool didCompleteChallenge;
}

abstract interface class SavingsRepository {
  Stream<List<SavingEntryEntity>> watchEntriesForChallenge(int challengeId);
  Future<List<SavingEntryEntity>> getEntriesForChallenge(int challengeId);
  Future<SaveSelectionResult> saveSelectedNumbers({
    required int challengeId,
    required List<int> numbers,
    DateTime? savedAt,
  });
  Future<void> deleteSavingEntry(int entryId);
  Future<bool> hasAnySavedOnDate({
    required DateTime localDate,
    bool activeChallengesOnly = true,
  });
}
