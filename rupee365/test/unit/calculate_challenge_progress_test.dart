import 'package:flutter_test/flutter_test.dart';
import 'package:rupee365/features/challenge/domain/usecases/calculate_challenge_progress.dart';
import 'package:rupee365/features/savings/domain/entities/saving_entry_entity.dart';

void main() {
  group('CalculateChallengeProgress', () {
    test(
      'computes triangular target formula accurately for presets and custom lengths',
      () {
        expect(CalculateChallengeProgress.calculateTotalTarget(0), 0);
        expect(CalculateChallengeProgress.calculateTotalTarget(-5), 0);
        expect(CalculateChallengeProgress.calculateTotalTarget(1), 1);
        expect(CalculateChallengeProgress.calculateTotalTarget(30), 465);
        expect(CalculateChallengeProgress.calculateTotalTarget(50), 1275);
        expect(CalculateChallengeProgress.calculateTotalTarget(100), 5050);
        expect(CalculateChallengeProgress.calculateTotalTarget(180), 16290);
        expect(CalculateChallengeProgress.calculateTotalTarget(365), 66795);
      },
    );

    test('generates sequential numbers from 1 to N', () {
      expect(CalculateChallengeProgress.generateNumbers(0), isEmpty);
      expect(CalculateChallengeProgress.generateNumbers(5), [1, 2, 3, 4, 5]);
      final full = CalculateChallengeProgress.generateNumbers(365);
      expect(full.length, 365);
      expect(full.first, 1);
      expect(full.last, 365);
    });

    test(
      'calculates flexible out-of-order savings accurately (360 + 5 + 100 + 1)',
      () {
        final now = DateTime(2026, 6, 10, 12, 0);
        final entries = [360, 5, 100, 1]
            .asMap()
            .entries
            .map(
              (e) => SavingEntryEntity(
                id: e.key + 1,
                challengeId: 1,
                selectedNumber: e.value,
                savedAt: DateTime(2026, 6, 10),
                createdAt: now,
              ),
            )
            .toList();

        final summary = CalculateChallengeProgress.compute(
          challengeLength: 365,
          entries: entries,
          now: now,
        );

        expect(summary.totalTarget, 66795);
        expect(summary.currentSavings, 466);
        expect(summary.remainingSavings, 66329);
        expect(summary.completedEntries, 4);
        expect(summary.remainingEntries, 361);
        expect(summary.isCompleted, isFalse);
        expect(summary.hasSavedToday, isTrue);
        expect(
          summary.progressPercentage,
          closeTo((466 / 66795) * 100, 0.0001),
        );
      },
    );

    test('handles empty challenge and zero entries safely', () {
      final zeroSummary = CalculateChallengeProgress.compute(
        challengeLength: 0,
        entries: const [],
      );
      expect(zeroSummary.totalTarget, 0);
      expect(zeroSummary.progressPercentage, 0);
      expect(zeroSummary.isCompleted, isFalse);

      final emptySummary = CalculateChallengeProgress.compute(
        challengeLength: 100,
        entries: const [],
      );
      expect(emptySummary.totalTarget, 5050);
      expect(emptySummary.currentSavings, 0);
      expect(emptySummary.remainingSavings, 5050);
      expect(emptySummary.completedEntries, 0);
      expect(emptySummary.remainingEntries, 100);
      expect(emptySummary.hasSavedToday, isFalse);
    });

    test('ignores duplicate numbers and detects completion cleanly', () {
      final day1 = DateTime(2026, 1, 1);
      final day2 = DateTime(2026, 1, 5);
      final entries = [
        SavingEntryEntity(
          id: 1,
          challengeId: 1,
          selectedNumber: 1,
          savedAt: day1,
          createdAt: day1,
        ),
        SavingEntryEntity(
          id: 2,
          challengeId: 1,
          selectedNumber: 1, // duplicate should be ignored
          savedAt: day1,
          createdAt: day1,
        ),
        SavingEntryEntity(
          id: 3,
          challengeId: 1,
          selectedNumber: 2,
          savedAt: day1,
          createdAt: day1,
        ),
        SavingEntryEntity(
          id: 4,
          challengeId: 1,
          selectedNumber: 3,
          savedAt: day1,
          createdAt: day1,
        ),
      ];

      final summary = CalculateChallengeProgress.compute(
        challengeLength: 3,
        entries: entries,
        now: day2,
      );

      expect(summary.totalTarget, 6);
      expect(summary.currentSavings, 6);
      expect(summary.remainingSavings, 0);
      expect(summary.completedEntries, 3);
      expect(summary.remainingEntries, 0);
      expect(summary.progressPercentage, 100.0);
      expect(summary.isCompleted, isTrue);
      expect(summary.hasSavedToday, isFalse);
    });

    test('computes current and longest streaks accurately', () {
      // Empty history
      final empty = CalculateChallengeProgress.calculateStreaks(
        savedDates: const [],
        now: DateTime(2026, 6, 10),
      );
      expect(empty.current, 0);
      expect(empty.longest, 0);

      // Multiple saves on the same day count as 1 streak day
      final sameDay = CalculateChallengeProgress.calculateStreaks(
        savedDates: [DateTime(2026, 6, 10, 9), DateTime(2026, 6, 10, 21)],
        now: DateTime(2026, 6, 10, 22),
      );
      expect(sameDay.current, 1);
      expect(sameDay.longest, 1);

      // Streak stays alive if last save was yesterday
      final activeFromYesterday = CalculateChallengeProgress.calculateStreaks(
        savedDates: [
          DateTime(2026, 6, 7),
          DateTime(2026, 6, 8),
          DateTime(2026, 6, 9),
        ],
        now: DateTime(2026, 6, 10),
      );
      expect(activeFromYesterday.current, 3);
      expect(activeFromYesterday.longest, 3);

      // Broken streak resets current to 0 while keeping best historical streak
      final broken = CalculateChallengeProgress.calculateStreaks(
        savedDates: [
          DateTime(2026, 6, 1),
          DateTime(2026, 6, 2),
          DateTime(2026, 6, 3),
          DateTime(2026, 6, 4),
          DateTime(2026, 6, 7),
        ],
        now: DateTime(2026, 6, 10),
      );
      expect(broken.current, 0);
      expect(broken.longest, 4);

      // Shorter active streak with longer past streak
      final mixed = CalculateChallengeProgress.calculateStreaks(
        savedDates: [
          DateTime(2026, 5, 1),
          DateTime(2026, 5, 2),
          DateTime(2026, 5, 3),
          DateTime(2026, 5, 4),
          DateTime(2026, 5, 5),
          DateTime(2026, 6, 9),
          DateTime(2026, 6, 10),
        ],
        now: DateTime(2026, 6, 10),
      );
      expect(mixed.current, 2);
      expect(mixed.longest, 5);
    });
  });
}
