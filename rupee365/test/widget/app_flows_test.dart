import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rupee365/app/app.dart';
import 'package:rupee365/core/database/app_database.dart';
import 'package:rupee365/core/services/core_providers.dart';
import 'package:rupee365/core/services/notification_service.dart';
import 'package:rupee365/core/services/storage_service.dart';
import 'package:rupee365/features/challenge/data/repositories/drift_challenge_repository.dart';
import 'package:rupee365/features/challenge/domain/repositories/challenge_repository.dart';
import 'package:rupee365/features/challenge/presentation/screens/create_challenge_screen.dart';
import 'package:rupee365/features/challenge/presentation/widgets/challenge_number_grid.dart';
import 'package:rupee365/features/savings/domain/entities/daily_savings_group.dart';
import 'package:rupee365/features/savings/domain/entities/saving_entry_entity.dart';
import 'package:rupee365/features/savings/presentation/widgets/savings_history_tile.dart';
import 'package:rupee365/shared/widgets/app_stat_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<bool> areNotificationsAllowed() async => true;

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<ReminderReconcileResult> reconcileDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
    required bool hasActiveChallenge,
    required bool hasSavedToday,
  }) async {
    return ReminderReconcileResult(
      scheduled: enabled && hasActiveChallenge,
      permissionGranted: true,
    );
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<({AppDatabase db, StorageService storage})> createTestEnv({
    bool onboardingComplete = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_complete': onboardingComplete,
    });
    final storage = await StorageService.create();
    final db = AppDatabase(NativeDatabase.memory());
    return (db: db, storage: storage);
  }

  Widget wrapApp({
    required AppDatabase db,
    required StorageService storage,
    Widget? home,
  }) {
    final overrides = [
      storageServiceProvider.overrideWithValue(storage),
      appDatabaseProvider.overrideWithValue(db),
      notificationServiceProvider.overrideWithValue(_FakeNotificationService()),
    ];

    if (home != null) {
      return ProviderScope(
        overrides: overrides,
        child: MaterialApp(home: home),
      );
    }

    return ProviderScope(overrides: overrides, child: const Rupee365App());
  }

  Future<void> disposeTree(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(db.close);
  }

  testWidgets('onboarding skips directly to empty dashboard', (tester) async {
    final env = await createTestEnv(onboardingComplete: false);

    await tester.pumpWidget(wrapApp(db: env.db, storage: env.storage));
    await tester.pumpAndSettle();

    expect(find.text('Pick any number, anytime'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Start your first challenge'), findsOneWidget);
    expect(find.text('Create Challenge'), findsOneWidget);

    await disposeTree(tester, env.db);
  });

  testWidgets(
    'create challenge form previews target for presets and custom lengths',
    (tester) async {
      final env = await createTestEnv(onboardingComplete: true);

      await tester.pumpWidget(
        wrapApp(
          db: env.db,
          storage: env.storage,
          home: const CreateChallengeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Default 365 days preview
      expect(find.text('₹66,795'), findsOneWidget);

      // Select 100 Days preset -> ₹5,050
      await tester.tap(find.text('100 Days'));
      await tester.pumpAndSettle();
      expect(find.text('₹5,050'), findsOneWidget);

      // Select 30 Days preset -> ₹465
      await tester.tap(find.text('30 Days'));
      await tester.pumpAndSettle();
      expect(find.text('₹465'), findsOneWidget);

      // Select Custom and enter 10 -> ₹55
      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Custom Number of Entries (N)'),
        '10',
      );
      await tester.pumpAndSettle();
      expect(find.text('₹55'), findsOneWidget);

      await disposeTree(tester, env.db);
    },
  );

  testWidgets(
    'dashboard supports flexible multi-number selection and updates totals',
    (tester) async {
      final env = await createTestEnv(onboardingComplete: true);

      final repo = DriftChallengeRepository(env.db);
      await tester.runAsync(
        () => repo.createChallenge(
          const CreateChallengeParams(
            name: 'Quick Test',
            challengeLength: 10,
            currencyCode: 'INR',
            reminderEnabled: false,
            reminderHour: 20,
            reminderMinute: 0,
          ),
        ),
      );

      await tester.pumpWidget(wrapApp(db: env.db, storage: env.storage));
      await tester.pumpAndSettle();

      expect(find.text('Quick Test'), findsOneWidget);
      // Both Total Target and Remaining start at ₹55.
      expect(find.text('₹55'), findsNWidgets(2));

      // Scroll down to reveal number grid
      await tester.scrollUntilVisible(
        find.text('Savings Grid (1–10)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Tap non-sequential numbers: 10 and 2 inside the number grid
      final num10 = find.descendant(
        of: find.byType(ChallengeNumberGrid),
        matching: find.text('10'),
      );
      final num2 = find.descendant(
        of: find.byType(ChallengeNumberGrid),
        matching: find.text('2'),
      );
      await tester.scrollUntilVisible(
        num10,
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(num10);
      await tester.pumpAndSettle();
      await tester.tap(num10);
      await tester.pumpAndSettle();

      // Scroll slightly so number 2 sits clearly above the sticky selection bar.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
      await tester.pumpAndSettle();
      await tester.ensureVisible(num2);
      await tester.pumpAndSettle();
      await tester.tap(num2);
      await tester.pumpAndSettle();

      // Sticky bar displays combined selection total ₹12
      expect(find.text('2 numbers selected'), findsOneWidget);
      expect(find.text('₹12'), findsOneWidget);

      // Open confirmation sheet and save
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Savings'), findsOneWidget);

      await tester.tap(find.text('Save ₹12'));
      await tester.pumpAndSettle();

      // Scroll back up to verify dashboard updated
      await tester.scrollUntilVisible(
        find.text('Current Savings'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('₹12'), findsWidgets);
      expect(find.text('₹43'), findsOneWidget); // Remaining = 55 - 12
      expect(find.text('2 / 10 entries'), findsOneWidget);

      await disposeTree(tester, env.db);
    },
  );

  testWidgets(
    'desktop web layout renders NavigationRail, no quick actions, and equal-height stat cards',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final env = await createTestEnv(onboardingComplete: true);
      final repo = DriftChallengeRepository(env.db);
      await tester.runAsync(
        () => repo.createChallenge(
          const CreateChallengeParams(
            name: 'Web Responsive Goal',
            challengeLength: 30,
            currencyCode: 'INR',
            reminderEnabled: false,
            reminderHour: 20,
            reminderMinute: 0,
          ),
        ),
      );

      await tester.pumpWidget(wrapApp(db: env.db, storage: env.storage));
      await tester.pumpAndSettle();

      // Uses NavigationRail on desktop width instead of bottom NavigationBar.
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      // Removed quick actions and stat cards are gone; Streak & start date pill remain in hero card.
      expect(find.text('New Goal'), findsNothing);
      expect(find.text('Switch (1)'), findsNothing);
      expect(find.text('Entries Left'), findsNothing);
      expect(find.text('Challenge Size'), findsNothing);
      expect(find.text('Start Date'), findsNothing);
      expect(find.text('Completed'), findsNothing);
      expect(find.byType(AppStatCard), findsNothing);
      expect(find.text('Not started'), findsOneWidget);
      expect(find.text('Streak'), findsOneWidget);
      expect(find.text('0 days'), findsOneWidget);

      await disposeTree(tester, env.db);
    },
  );

  testWidgets('history tile allows undo within 18h and locks older entries', (
    tester,
  ) async {
    final now = DateTime(2026, 6, 10, 20, 0);
    final unlocked = SavingEntryEntity(
      id: 1,
      challengeId: 1,
      selectedNumber: 50,
      savedAt: DateTime(2026, 6, 10),
      createdAt: now.subtract(const Duration(hours: 2)),
    );
    final locked = SavingEntryEntity(
      id: 2,
      challengeId: 1,
      selectedNumber: 100,
      savedAt: DateTime(2026, 6, 10),
      createdAt: now.subtract(const Duration(hours: 19)),
    );
    final group = DailySavingsGroup(
      date: DateTime(2026, 6, 10),
      entries: [unlocked, locked],
      totalAmount: 150,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SavingsHistoryTile(
            group: group,
            currencyCode: 'INR',
            now: now,
            onDeleteEntry: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Unlocked entry renders removable InputChip with close icon; locked renders lock icon.
    expect(find.byType(InputChip), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
    expect(find.text('₹50'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget);
  });

  testWidgets('grid toggles selection on second tap and undoes saved entry', (
    tester,
  ) async {
    final env = await createTestEnv(onboardingComplete: true);
    final repo = DriftChallengeRepository(env.db);
    await tester.runAsync(
      () => repo.createChallenge(
        const CreateChallengeParams(
          name: 'Undo Grid Goal',
          challengeLength: 5,
          currencyCode: 'INR',
          reminderEnabled: false,
          reminderHour: 20,
          reminderMinute: 0,
        ),
      ),
    );

    await tester.pumpWidget(wrapApp(db: env.db, storage: env.storage));
    await tester.pumpAndSettle();

    final num4 = find.descendant(
      of: find.byType(ChallengeNumberGrid),
      matching: find.text('4'),
    );
    await tester.scrollUntilVisible(
      num4,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(num4);
    await tester.pumpAndSettle();

    // First tap selects 4; scroll clear of sticky bar, then second tap deselects it.
    await tester.tap(num4);
    await tester.pumpAndSettle();
    expect(find.text('1 number selected'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -140));
    await tester.pumpAndSettle();
    await tester.tap(num4);
    await tester.pumpAndSettle();
    expect(find.text('1 number selected'), findsNothing);

    // Save 4 permanently, then tap saved 4 in the grid to trigger undo dialog.
    await tester.tap(num4);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save ₹4'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(num4);
    await tester.pumpAndSettle();
    await tester.tap(num4);
    await tester.pumpAndSettle();
    expect(find.text('Undo ₹4?'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('0 / 5 entries'), findsOneWidget);

    await disposeTree(tester, env.db);
  });
}
