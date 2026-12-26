import 'package:flutter_test/flutter_test.dart';
import 'package:rupee365/core/services/notification_service.dart';
import 'package:rupee365/core/utils/currency_formatter.dart';
import 'package:rupee365/core/utils/validators.dart';
import 'package:rupee365/features/savings/domain/entities/saving_entry_entity.dart';
import 'package:rupee365/features/savings/domain/usecases/group_savings_by_date.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  });

  group('Validators', () {
    test('validates challenge names properly', () {
      expect(Validators.validateChallengeName(''), isNotNull);
      expect(Validators.validateChallengeName(' '), isNotNull);
      expect(Validators.validateChallengeName('A'), isNotNull);
      expect(Validators.validateChallengeName('a' * 61), isNotNull);
      expect(Validators.validateChallengeName('Emergency Fund'), isNull);
    });

    test('validates custom challenge lengths properly', () {
      expect(Validators.validateChallengeLength(''), isNotNull);
      expect(Validators.validateChallengeLength('abc'), isNotNull);
      expect(Validators.validateChallengeLength('0'), isNotNull);
      expect(Validators.validateChallengeLength('-10'), isNotNull);
      expect(Validators.validateChallengeLength('5000'), isNotNull);
      expect(Validators.validateChallengeLength('1'), isNull);
      expect(Validators.validateChallengeLength('365'), isNull);
      expect(Validators.parseChallengeLength('100'), 100);
    });
  });

  group('CurrencyFormatter', () {
    test('formats INR with Indian grouping and no decimals', () {
      expect(CurrencyFormatter.format(66795, currencyCode: 'INR'), '₹66,795');
      expect(
        CurrencyFormatter.format(100000, currencyCode: 'INR'),
        '₹1,00,000',
      );
      expect(CurrencyFormatter.format(466, currencyCode: 'INR'), '₹466');
    });
  });

  group('GroupSavingsByDate', () {
    test(
      'groups entries by calendar date newest-first and sorts numbers ascending',
      () {
        final entries = [
          SavingEntryEntity(
            id: 1,
            challengeId: 1,
            selectedNumber: 4,
            savedAt: DateTime(2026, 1, 15, 9, 0),
            createdAt: DateTime(2026, 1, 15, 9, 0),
          ),
          SavingEntryEntity(
            id: 2,
            challengeId: 1,
            selectedNumber: 1,
            savedAt: DateTime(2026, 1, 15, 18, 30),
            createdAt: DateTime(2026, 1, 15, 18, 30),
          ),
          SavingEntryEntity(
            id: 3,
            challengeId: 1,
            selectedNumber: 100,
            savedAt: DateTime(2026, 1, 16, 10, 0),
            createdAt: DateTime(2026, 1, 16, 10, 0),
          ),
          SavingEntryEntity(
            id: 4,
            challengeId: 1,
            selectedNumber: 50,
            savedAt: DateTime(2026, 1, 16, 15, 0),
            createdAt: DateTime(2026, 1, 16, 15, 0),
          ),
        ];

        final groups = GroupSavingsByDate.call(entries);
        expect(groups.length, 2);

        // Newest first (Jan 16)
        expect(groups[0].date, DateTime(2026, 1, 16));
        expect(groups[0].entries.map((e) => e.selectedNumber).toList(), [
          50,
          100,
        ]);
        expect(groups[0].totalAmount, 150);

        // Older (Jan 15)
        expect(groups[1].date, DateTime(2026, 1, 15));
        expect(groups[1].entries.map((e) => e.selectedNumber).toList(), [1, 4]);
        expect(groups[1].totalAmount, 5);
      },
    );

    test('enforces 18-hour undo window on saving entries', () {
      final createdAt = DateTime(2026, 6, 10, 8, 0);
      final entry = SavingEntryEntity(
        id: 1,
        challengeId: 1,
        selectedNumber: 50,
        savedAt: DateTime(2026, 6, 10),
        createdAt: createdAt,
      );

      expect(entry.canUndo(now: createdAt), isTrue);
      expect(
        entry.remainingUndoTime(now: createdAt),
        const Duration(hours: 18),
      );

      final justBefore = createdAt.add(const Duration(hours: 17, minutes: 59));
      expect(entry.canUndo(now: justBefore), isTrue);
      expect(
        entry.remainingUndoTime(now: justBefore),
        const Duration(minutes: 1),
      );

      final atLimit = createdAt.add(const Duration(hours: 18));
      expect(entry.canUndo(now: atLimit), isFalse);
      expect(entry.remainingUndoTime(now: atLimit), Duration.zero);

      final afterLimit = createdAt.add(const Duration(hours: 24));
      expect(entry.canUndo(now: afterLimit), isFalse);
      expect(entry.remainingUndoTime(now: afterLimit), Duration.zero);
    });
  });

  group('NotificationService scheduling logic', () {
    late tz.Location location;

    setUp(() {
      location = tz.getLocation('Asia/Kolkata');
    });

    test(
      'schedules today when not saved today and reminder time is in future',
      () {
        final now = tz.TZDateTime(location, 2026, 6, 10, 14, 0);
        final next = NotificationService.computeNextReminderDateTime(
          now: now,
          hour: 20,
          minute: 0,
          hasSavedToday: false,
        );
        expect(next, tz.TZDateTime(location, 2026, 6, 10, 20, 0));
      },
    );

    test('skips today and schedules tomorrow when already saved today', () {
      final now = tz.TZDateTime(location, 2026, 6, 10, 14, 0);
      final next = NotificationService.computeNextReminderDateTime(
        now: now,
        hour: 20,
        minute: 0,
        hasSavedToday: true,
      );
      expect(next, tz.TZDateTime(location, 2026, 6, 11, 20, 0));
    });

    test('schedules tomorrow when reminder time already passed today', () {
      final now = tz.TZDateTime(location, 2026, 6, 10, 21, 30);
      final next = NotificationService.computeNextReminderDateTime(
        now: now,
        hour: 20,
        minute: 0,
        hasSavedToday: false,
      );
      expect(next, tz.TZDateTime(location, 2026, 6, 11, 20, 0));
    });
  });
}
