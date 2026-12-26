import 'package:drift/drift.dart';

/// Stores user-configured savings challenges.
///
/// Calculated progress totals (currentSavings, remainingSavings, completedEntries)
/// are intentionally NOT duplicated here — they are computed dynamically from
/// the [Savings] rows in the domain layer.
@DataClassName('ChallengeRow')
class Challenges extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  IntColumn get challengeLength => integer()();

  TextColumn get currencyCode =>
      text().withLength(min: 3, max: 3).withDefault(const Constant('INR'))();

  /// Total target computed from N * (N + 1) / 2 at creation time.
  IntColumn get targetAmount => integer()();

  /// Remains null until the user completes their FIRST savings selection.
  DateTimeColumn get startDate => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  /// Stored as ChallengeStatus.dbValue: 'not_started', 'active', 'completed'.
  TextColumn get status => text().withDefault(const Constant('not_started'))();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  IntColumn get reminderHour => integer().withDefault(const Constant(20))();

  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();
}
