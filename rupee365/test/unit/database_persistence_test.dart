import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rupee365/core/database/app_database.dart';
import 'package:rupee365/core/errors/app_exception.dart';
import 'package:rupee365/features/challenge/data/repositories/drift_challenge_repository.dart';
import 'package:rupee365/features/challenge/domain/repositories/challenge_repository.dart';
import 'package:rupee365/features/savings/data/repositories/drift_savings_repository.dart';
import 'package:rupee365/shared/enums/challenge_status.dart';

void main() {
  late AppDatabase db;
  late DriftChallengeRepository challengeRepo;
  late DriftSavingsRepository savingsRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    challengeRepo = DriftChallengeRepository(db);
    savingsRepo = DriftSavingsRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> createSampleChallenge({
    String name = 'Test Challenge',
    int length = 5,
  }) async {
    final created = await challengeRepo.createChallenge(
      CreateChallengeParams(
        name: name,
        challengeLength: length,
        currencyCode: 'INR',
        reminderEnabled: true,
        reminderHour: 20,
        reminderMinute: 0,
      ),
    );
    return created.id;
  }

  test('challenge does not start until first saving selection', () async {
    final id = await createSampleChallenge(length: 30);
    final initial = await challengeRepo.getChallengeById(id);

    expect(initial, isNotNull);
    expect(initial!.startDate, isNull);
    expect(initial.status, ChallengeStatus.notStarted);
    expect(initial.targetAmount, 465);

    final firstSaveDate = DateTime(2026, 1, 15);
    final result = await savingsRepo.saveSelectedNumbers(
      challengeId: id,
      numbers: [30, 1],
      savedAt: firstSaveDate,
    );

    expect(result.didStartChallenge, isTrue);
    expect(result.didCompleteChallenge, isFalse);

    final afterStart = await challengeRepo.getChallengeById(id);
    expect(afterStart!.startDate, DateTime(2026, 1, 15));
    expect(afterStart.status, ChallengeStatus.active);
  });

  test('prevents duplicate selections inside the same challenge', () async {
    final id = await createSampleChallenge(length: 10);
    await savingsRepo.saveSelectedNumbers(challengeId: id, numbers: [5, 10]);

    expect(
      () => savingsRepo.saveSelectedNumbers(challengeId: id, numbers: [3, 5]),
      throwsA(isA<DuplicateSelectionException>()),
    );

    // Ensure transaction rolled back and 3 was NOT inserted.
    final entries = await savingsRepo.getEntriesForChallenge(id);
    expect(entries.map((e) => e.selectedNumber).toSet(), {5, 10});
  });

  test('rejects out-of-range numbers', () async {
    final id = await createSampleChallenge(length: 5);
    expect(
      () => savingsRepo.saveSelectedNumbers(challengeId: id, numbers: [6]),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => savingsRepo.saveSelectedNumbers(challengeId: id, numbers: [0]),
      throwsA(isA<ValidationException>()),
    );
  });

  test(
    'completes challenge when all numbers are saved and reverts on delete',
    () async {
      final id = await createSampleChallenge(length: 3);

      final first = await savingsRepo.saveSelectedNumbers(
        challengeId: id,
        numbers: [3, 1],
        savedAt: DateTime(2026, 2, 1),
      );
      expect(first.didCompleteChallenge, isFalse);

      final second = await savingsRepo.saveSelectedNumbers(
        challengeId: id,
        numbers: [2],
        savedAt: DateTime(2026, 2, 5),
      );
      expect(second.didCompleteChallenge, isTrue);

      final completed = await challengeRepo.getChallengeById(id);
      expect(completed!.status, ChallengeStatus.completed);
      expect(completed.completedAt, isNotNull);

      // Delete one entry -> reverts to active.
      final entryIdToDelete = second.savedEntries.first.id;
      await savingsRepo.deleteSavingEntry(entryIdToDelete);

      final reverted = await challengeRepo.getChallengeById(id);
      expect(reverted!.status, ChallengeStatus.active);
      expect(reverted.completedAt, isNull);

      // Delete remaining entries -> resets to notStarted and clears startDate.
      final remaining = await savingsRepo.getEntriesForChallenge(id);
      for (final entry in remaining) {
        await savingsRepo.deleteSavingEntry(entry.id);
      }
      final empty = await challengeRepo.getChallengeById(id);
      expect(empty!.status, ChallengeStatus.notStarted);
      expect(empty.startDate, isNull);
    },
  );

  test(
    'isolates savings across multiple challenges and cascades on delete',
    () async {
      final idA = await createSampleChallenge(name: 'Goal A', length: 10);
      final idB = await createSampleChallenge(name: 'Goal B', length: 10);

      await savingsRepo.saveSelectedNumbers(
        challengeId: idA,
        numbers: [5],
        savedAt: DateTime(2026, 3, 1),
      );
      // Same number 5 is completely valid in a different challenge.
      await savingsRepo.saveSelectedNumbers(
        challengeId: idB,
        numbers: [5, 10],
        savedAt: DateTime(2026, 3, 2),
      );

      expect((await savingsRepo.getEntriesForChallenge(idA)).length, 1);
      expect((await savingsRepo.getEntriesForChallenge(idB)).length, 2);

      expect(
        await savingsRepo.hasAnySavedOnDate(localDate: DateTime(2026, 3, 1)),
        isTrue,
      );
      expect(
        await savingsRepo.hasAnySavedOnDate(localDate: DateTime(2026, 3, 5)),
        isFalse,
      );

      await challengeRepo.deleteChallenge(idA);
      expect(await challengeRepo.getChallengeById(idA), isNull);
      expect((await savingsRepo.getEntriesForChallenge(idA)), isEmpty);
      expect((await savingsRepo.getEntriesForChallenge(idB)).length, 2);
    },
  );

  test('blocks deleting entries older than 18 hours', () async {
    final id = await createSampleChallenge(name: 'Undo Window Test', length: 5);
    final saveResult = await savingsRepo.saveSelectedNumbers(
      challengeId: id,
      numbers: [4],
      savedAt: DateTime.now(),
    );
    final entryId = saveResult.savedEntries.first.id;

    // Backdate createdAt to 18 hours and 1 minute ago.
    final expiredCreatedAt = DateTime.now().subtract(
      const Duration(hours: 18, minutes: 1),
    );
    await (db.update(db.savings)..where((t) => t.id.equals(entryId))).write(
      SavingsCompanion(createdAt: Value(expiredCreatedAt)),
    );

    expect(
      () => savingsRepo.deleteSavingEntry(entryId),
      throwsA(isA<UndoWindowExpiredException>()),
    );

    // Confirm entry remains untouched in the database.
    final entries = await savingsRepo.getEntriesForChallenge(id);
    expect(entries.length, 1);
    expect(entries.first.selectedNumber, 4);
  });
}
