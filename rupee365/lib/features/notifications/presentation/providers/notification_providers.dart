import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/core_providers.dart';
import '../../../../core/services/notification_service.dart';
import '../../../challenge/presentation/providers/challenge_providers.dart';
import '../../../savings/presentation/providers/savings_providers.dart';

class NotificationSettingsState {
  const NotificationSettingsState({
    required this.enabled,
    required this.hour,
    required this.minute,
    this.lastResult,
  });

  final bool enabled;
  final int hour;
  final int minute;
  final ReminderReconcileResult? lastResult;

  TimeOfDay get timeOfDay => TimeOfDay(hour: hour, minute: minute);

  NotificationSettingsState copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    ReminderReconcileResult? lastResult,
  }) {
    return NotificationSettingsState(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}

class NotificationSettingsNotifier extends Notifier<NotificationSettingsState> {
  @override
  NotificationSettingsState build() {
    final storage = ref.watch(storageServiceProvider);
    return NotificationSettingsState(
      enabled: storage.remindersEnabled,
      hour: storage.reminderHour,
      minute: storage.reminderMinute,
    );
  }

  Future<ReminderReconcileResult> setEnabled(bool enabled) async {
    final storage = ref.read(storageServiceProvider);
    final notifications = ref.read(notificationServiceProvider);

    if (enabled) {
      final granted = await notifications.requestPermissions();
      if (!granted) {
        // Still persist user intent as disabled if permission was denied,
        // and clearly return permissionGranted = false so UI informs user.
        await storage.setRemindersEnabled(false);
        const result = ReminderReconcileResult(
          scheduled: false,
          permissionGranted: false,
          reason:
              'Notification permission was denied. Enable notifications in device settings to receive daily reminders.',
        );
        state = state.copyWith(enabled: false, lastResult: result);
        return result;
      }
    }

    await storage.setRemindersEnabled(enabled);
    state = state.copyWith(enabled: enabled);
    return reconcile();
  }

  Future<ReminderReconcileResult> setReminderTime(TimeOfDay time) async {
    final storage = ref.read(storageServiceProvider);
    await storage.setReminderTime(time.hour, time.minute);
    state = state.copyWith(hour: time.hour, minute: time.minute);
    return reconcile();
  }

  /// Reconciles notification state against live SQLite challenge & savings data.
  /// Call on app launch, resume, save, delete, and challenge changes.
  Future<ReminderReconcileResult> reconcile() async {
    final notifications = ref.read(notificationServiceProvider);
    final challengeRepo = ref.read(challengeRepositoryProvider);
    final savingsRepo = ref.read(savingsRepositoryProvider);

    final challenges = await challengeRepo.getAllChallenges();
    final hasActiveChallenge = challenges.any(
      (c) => c.isActive && c.reminderEnabled,
    );

    final hasSavedToday = hasActiveChallenge
        ? await savingsRepo.hasAnySavedOnDate(
            localDate: DateTime.now(),
            activeChallengesOnly: true,
          )
        : false;

    final result = await notifications.reconcileDailyReminder(
      enabled: state.enabled,
      hour: state.hour,
      minute: state.minute,
      hasActiveChallenge: hasActiveChallenge,
      hasSavedToday: hasSavedToday,
    );

    state = state.copyWith(lastResult: result);
    return result;
  }
}

final notificationSettingsProvider =
    NotifierProvider<NotificationSettingsNotifier, NotificationSettingsState>(
      NotificationSettingsNotifier.new,
    );
