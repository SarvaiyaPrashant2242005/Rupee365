import 'package:drift/drift.dart';

import 'challenges_table.dart';

/// Stores individual saved numbers belonging to a challenge.
///
/// Enforces uniqueness per (challengeId, selectedNumber) so the same number
/// can never be saved twice in the same challenge.
@DataClassName('SavingRow')
@TableIndex(
  name: 'idx_savings_challenge_saved_at',
  columns: {#challengeId, #savedAt},
)
class Savings extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get challengeId =>
      integer().references(Challenges, #id, onDelete: KeyAction.cascade)();

  IntColumn get selectedNumber => integer()();

  /// Local calendar date (normalized to start of day) when the saving occurred.
  DateTimeColumn get savedAt => dateTime()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {challengeId, selectedNumber},
  ];
}
