import 'package:drift/drift.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/extensions/datetime_extensions.dart';
import '../../../../shared/enums/challenge_status.dart';
import '../../domain/entities/saving_entry_entity.dart';
import '../../domain/repositories/savings_repository.dart';

class DriftSavingsRepository implements SavingsRepository {
  DriftSavingsRepository(this._db);

  final AppDatabase _db;

  SavingEntryEntity _mapRow(SavingRow row) {
    return SavingEntryEntity(
      id: row.id,
      challengeId: row.challengeId,
      selectedNumber: row.selectedNumber,
      savedAt: row.savedAt,
      createdAt: row.createdAt,
    );
  }

  @override
  Stream<List<SavingEntryEntity>> watchEntriesForChallenge(int challengeId) {
    final query = _db.select(_db.savings)
      ..where((t) => t.challengeId.equals(challengeId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.savedAt, mode: OrderingMode.desc),
        (t) =>
            OrderingTerm(expression: t.selectedNumber, mode: OrderingMode.asc),
      ]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Future<List<SavingEntryEntity>> getEntriesForChallenge(
    int challengeId,
  ) async {
    try {
      final query = _db.select(_db.savings)
        ..where((t) => t.challengeId.equals(challengeId))
        ..orderBy([
          (t) => OrderingTerm(expression: t.savedAt, mode: OrderingMode.desc),
          (t) => OrderingTerm(
            expression: t.selectedNumber,
            mode: OrderingMode.asc,
          ),
        ]);
      final rows = await query.get();
      return rows.map(_mapRow).toList();
    } catch (e) {
      throw DatabaseException('Failed to load savings history.', e);
    }
  }

  @override
  Future<SaveSelectionResult> saveSelectedNumbers({
    required int challengeId,
    required List<int> numbers,
    DateTime? savedAt,
  }) async {
    if (numbers.isEmpty) {
      throw const ValidationException('Select at least one number to save.');
    }

    final uniqueNumbers = numbers.toSet().toList()..sort();
    if (uniqueNumbers.length != numbers.length) {
      throw const ValidationException(
        'Duplicate numbers were found in your selection.',
      );
    }

    final now = DateTime.now();
    final effectiveSavedAt = (savedAt ?? now).dateOnly;

    try {
      return await _db.transaction(() async {
        final challenge = await (_db.select(
          _db.challenges,
        )..where((t) => t.id.equals(challengeId))).getSingleOrNull();

        if (challenge == null) {
          throw const NotFoundException('Challenge not found.');
        }

        // Validate every number is inside 1..challengeLength
        final outOfRange = uniqueNumbers
            .where((n) => n < 1 || n > challenge.challengeLength)
            .toList();
        if (outOfRange.isNotEmpty) {
          throw ValidationException(
            'Numbers must be between 1 and ${challenge.challengeLength}.',
          );
        }

        final existingRows = await (_db.select(
          _db.savings,
        )..where((t) => t.challengeId.equals(challengeId))).get();

        final existingSet = existingRows.map((r) => r.selectedNumber).toSet();
        final duplicates = uniqueNumbers
            .where(existingSet.contains)
            .toList(growable: false);

        if (duplicates.isNotEmpty) {
          throw DuplicateSelectionException(duplicates);
        }

        final insertedEntities = <SavingEntryEntity>[];
        for (final number in uniqueNumbers) {
          final id = await _db
              .into(_db.savings)
              .insert(
                SavingsCompanion.insert(
                  challengeId: challengeId,
                  selectedNumber: number,
                  savedAt: effectiveSavedAt,
                  createdAt: now,
                ),
              );
          insertedEntities.add(
            SavingEntryEntity(
              id: id,
              challengeId: challengeId,
              selectedNumber: number,
              savedAt: effectiveSavedAt,
              createdAt: now,
            ),
          );
        }

        final totalEntriesAfter = existingRows.length + uniqueNumbers.length;
        final didStartChallenge = challenge.startDate == null;
        final didCompleteChallenge =
            totalEntriesAfter >= challenge.challengeLength;

        final newStatus = didCompleteChallenge
            ? ChallengeStatus.completed
            : ChallengeStatus.active;

        await (_db.update(
          _db.challenges,
        )..where((t) => t.id.equals(challengeId))).write(
          ChallengesCompanion(
            startDate: didStartChallenge
                ? Value(effectiveSavedAt)
                : const Value.absent(),
            status: Value(newStatus.dbValue),
            completedAt: didCompleteChallenge ? Value(now) : const Value(null),
          ),
        );

        return SaveSelectionResult(
          savedEntries: insertedEntities,
          didStartChallenge: didStartChallenge,
          didCompleteChallenge: didCompleteChallenge,
        );
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to save selected numbers.', e);
    }
  }

  @override
  Future<void> deleteSavingEntry(int entryId) async {
    try {
      await _db.transaction(() async {
        final targetRow = await (_db.select(
          _db.savings,
        )..where((t) => t.id.equals(entryId))).getSingleOrNull();

        if (targetRow == null) {
          throw const NotFoundException('Saving entry not found.');
        }

        final elapsed = DateTime.now().difference(targetRow.createdAt);
        if (elapsed >= AppConstants.undoWindow) {
          throw const UndoWindowExpiredException();
        }

        final challengeId = targetRow.challengeId;

        await (_db.delete(
          _db.savings,
        )..where((t) => t.id.equals(entryId))).go();

        final remainingRows = await (_db.select(
          _db.savings,
        )..where((t) => t.challengeId.equals(challengeId))).get();

        final challenge = await (_db.select(
          _db.challenges,
        )..where((t) => t.id.equals(challengeId))).getSingleOrNull();

        if (challenge == null) return;

        if (remainingRows.isEmpty) {
          await (_db.update(
            _db.challenges,
          )..where((t) => t.id.equals(challengeId))).write(
            ChallengesCompanion(
              status: Value(ChallengeStatus.notStarted.dbValue),
              startDate: const Value(null),
              completedAt: const Value(null),
            ),
          );
        } else if (remainingRows.length < challenge.challengeLength &&
            challenge.status == ChallengeStatus.completed.dbValue) {
          await (_db.update(
            _db.challenges,
          )..where((t) => t.id.equals(challengeId))).write(
            ChallengesCompanion(
              status: Value(ChallengeStatus.active.dbValue),
              completedAt: const Value(null),
            ),
          );
        }
      });
    } on AppException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to delete saving entry.', e);
    }
  }

  @override
  Future<bool> hasAnySavedOnDate({
    required DateTime localDate,
    bool activeChallengesOnly = true,
  }) async {
    try {
      final dayStart = localDate.dateOnly;
      final dayEnd = dayStart.add(const Duration(days: 1));

      if (!activeChallengesOnly) {
        final query = _db.select(_db.savings)
          ..where(
            (t) =>
                t.savedAt.isBiggerOrEqualValue(dayStart) &
                t.savedAt.isSmallerThanValue(dayEnd),
          )
          ..limit(1);
        final rows = await query.get();
        return rows.isNotEmpty;
      }

      final joined =
          _db.select(_db.savings).join([
              innerJoin(
                _db.challenges,
                _db.challenges.id.equalsExp(_db.savings.challengeId),
              ),
            ])
            ..where(
              _db.challenges.status.equals(ChallengeStatus.active.dbValue) &
                  _db.savings.savedAt.isBiggerOrEqualValue(dayStart) &
                  _db.savings.savedAt.isSmallerThanValue(dayEnd),
            )
            ..limit(1);

      final rows = await joined.get();
      return rows.isNotEmpty;
    } catch (e) {
      throw DatabaseException('Failed to check daily savings status.', e);
    }
  }
}
