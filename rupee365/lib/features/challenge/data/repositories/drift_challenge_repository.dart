import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/enums/challenge_status.dart';
import '../../domain/entities/challenge_entity.dart';
import '../../domain/repositories/challenge_repository.dart';
import '../../domain/usecases/calculate_challenge_progress.dart';

class DriftChallengeRepository implements ChallengeRepository {
  DriftChallengeRepository(this._db);

  final AppDatabase _db;

  ChallengeEntity _mapRow(ChallengeRow row) {
    return ChallengeEntity(
      id: row.id,
      name: row.name,
      challengeLength: row.challengeLength,
      currencyCode: row.currencyCode,
      targetAmount: row.targetAmount,
      startDate: row.startDate,
      createdAt: row.createdAt,
      completedAt: row.completedAt,
      status: ChallengeStatus.fromDbValue(row.status),
      reminderEnabled: row.reminderEnabled,
      reminderHour: row.reminderHour,
      reminderMinute: row.reminderMinute,
    );
  }

  @override
  Stream<List<ChallengeEntity>> watchAllChallenges() {
    final query = _db.select(_db.challenges)
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
        (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
      ]);
    return query.watch().map((rows) => rows.map(_mapRow).toList());
  }

  @override
  Stream<ChallengeEntity?> watchChallengeById(int id) {
    final query = _db.select(_db.challenges)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _mapRow(row),
    );
  }

  @override
  Future<List<ChallengeEntity>> getAllChallenges() async {
    try {
      final query = _db.select(_db.challenges)
        ..orderBy([
          (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
        ]);
      final rows = await query.get();
      return rows.map(_mapRow).toList();
    } catch (e) {
      throw DatabaseException('Failed to load challenges.', e);
    }
  }

  @override
  Future<ChallengeEntity?> getChallengeById(int id) async {
    try {
      final query = _db.select(_db.challenges)..where((t) => t.id.equals(id));
      final row = await query.getSingleOrNull();
      return row == null ? null : _mapRow(row);
    } catch (e) {
      throw DatabaseException('Failed to load challenge.', e);
    }
  }

  @override
  Future<ChallengeEntity> createChallenge(CreateChallengeParams params) async {
    try {
      final target = CalculateChallengeProgress.calculateTotalTarget(
        params.challengeLength,
      );
      final now = DateTime.now();

      final companion = ChallengesCompanion.insert(
        name: params.name.trim(),
        challengeLength: params.challengeLength,
        currencyCode: Value(params.currencyCode.toUpperCase()),
        targetAmount: target,
        startDate: const Value(null), // Starts only on FIRST saving selection.
        createdAt: now,
        completedAt: const Value(null),
        status: Value(ChallengeStatus.notStarted.dbValue),
        reminderEnabled: Value(params.reminderEnabled),
        reminderHour: Value(params.reminderHour),
        reminderMinute: Value(params.reminderMinute),
      );

      final insertedId = await _db.into(_db.challenges).insert(companion);
      final row = await (_db.select(
        _db.challenges,
      )..where((t) => t.id.equals(insertedId))).getSingle();
      return _mapRow(row);
    } catch (e) {
      throw DatabaseException('Failed to create challenge.', e);
    }
  }

  @override
  Future<void> updateChallengeReminder({
    required int challengeId,
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    try {
      final count =
          await (_db.update(
            _db.challenges,
          )..where((t) => t.id.equals(challengeId))).write(
            ChallengesCompanion(
              reminderEnabled: Value(enabled),
              reminderHour: Value(hour),
              reminderMinute: Value(minute),
            ),
          );
      if (count == 0) {
        throw const NotFoundException('Challenge not found.');
      }
    } on AppException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to update reminder settings.', e);
    }
  }

  @override
  Future<void> deleteChallenge(int challengeId) async {
    try {
      final deleted = await (_db.delete(
        _db.challenges,
      )..where((t) => t.id.equals(challengeId))).go();
      if (deleted == 0) {
        throw const NotFoundException('Challenge not found.');
      }
    } on AppException {
      rethrow;
    } catch (e) {
      throw DatabaseException('Failed to delete challenge.', e);
    }
  }
}
