import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../constants/app_constants.dart';

/// Result of attempting to reconcile the daily missed-day reminder.
class ReminderReconcileResult {
  const ReminderReconcileResult({
    required this.scheduled,
    required this.permissionGranted,
    this.nextTriggerTime,
    this.reason,
  });

  final bool scheduled;
  final bool permissionGranted;
  final DateTime? nextTriggerTime;
  final String? reason;
}

/// Manages offline local notifications and missed-day reminder scheduling.
///
/// Strategy for missed-day reminders without background SQLite access:
/// - A single consolidated repeating daily notification is scheduled using
///   [DateTimeComponents.time] (preventing duplicates across multiple challenges).
/// - Whenever the app opens, resumes, saves an entry, deletes an entry, or
///   changes settings, [reconcileDailyReminder] runs:
///   - If reminders are disabled or no challenge needs reminding: cancels it.
///   - If the user has NOT saved today and today's reminder time is still in
///     the future: schedules daily starting TODAY.
///   - If the user HAS saved today (or today's time already passed): schedules
///     daily starting TOMORROW, so no reminder fires for today.
class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  String? _currentTimezone;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    await _refreshLocalTimezone();

    if (!_isMobilePlatform) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: androidSettings,
          iOS: darwinSettings,
        ),
      );
      _initialized = true;
    } catch (_) {
      // Fail gracefully in environments where platform channels are unavailable.
      _initialized = false;
    }
  }

  /// Refreshes the local IANA timezone to handle user travel or timezone changes.
  Future<void> _refreshLocalTimezone() async {
    if (kIsWeb) return;
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      if (_currentTimezone != info.identifier) {
        tz.setLocalLocation(tz.getLocation(info.identifier));
        _currentTimezone = info.identifier;
      }
    } catch (_) {
      // Fallback safely to UTC if platform timezone lookup fails.
      if (_currentTimezone == null) {
        tz.setLocalLocation(tz.UTC);
        _currentTimezone = 'UTC';
      }
    }
  }

  Future<bool> requestPermissions() async {
    if (!_isMobilePlatform) return false;
    await initialize();
    if (!_initialized) return false;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosImpl = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<bool> areNotificationsAllowed() async {
    if (!_isMobilePlatform) return false;
    await initialize();
    if (!_initialized) return false;

    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await androidImpl?.areNotificationsEnabled() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosImpl = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final permissions = await iosImpl?.checkPermissions();
        return permissions?.isEnabled ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<void> cancelDailyReminder() async {
    if (!_isMobilePlatform || !_initialized) return;
    try {
      await _plugin.cancel(id: AppConstants.dailyReminderNotificationId);
    } catch (_) {
      // Ignore cancel errors on unsupported devices.
    }
  }

  Future<ReminderReconcileResult> reconcileDailyReminder({
    required bool enabled,
    required int hour,
    required int minute,
    required bool hasActiveChallenge,
    required bool hasSavedToday,
  }) async {
    await initialize();
    await _refreshLocalTimezone();

    if (!enabled) {
      await cancelDailyReminder();
      return const ReminderReconcileResult(
        scheduled: false,
        permissionGranted: true,
        reason: 'Reminders are turned off.',
      );
    }

    if (!hasActiveChallenge) {
      await cancelDailyReminder();
      return const ReminderReconcileResult(
        scheduled: false,
        permissionGranted: true,
        reason: 'No active challenge to remind.',
      );
    }

    if (!_isMobilePlatform || !_initialized) {
      return const ReminderReconcileResult(
        scheduled: false,
        permissionGranted: false,
        reason: 'Notifications are available on Android and iOS devices.',
      );
    }

    final allowed = await areNotificationsAllowed();
    if (!allowed) {
      await cancelDailyReminder();
      return const ReminderReconcileResult(
        scheduled: false,
        permissionGranted: false,
        reason: 'Notification permission is not granted.',
      );
    }

    final nextTime = computeNextReminderDateTime(
      now: tz.TZDateTime.now(tz.local),
      hour: hour,
      minute: minute,
      hasSavedToday: hasSavedToday,
    );

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.notificationChannelId,
        AppConstants.notificationChannelName,
        channelDescription: AppConstants.notificationChannelDescription,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    try {
      // Cancel previous schedule first so only a single consolidated alarm exists.
      await _plugin.cancel(id: AppConstants.dailyReminderNotificationId);
      await _plugin.zonedSchedule(
        id: AppConstants.dailyReminderNotificationId,
        title: AppConstants.missedDayReminderTitle,
        body: AppConstants.missedDayReminderBody,
        scheduledDate: nextTime,
        notificationDetails: notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return ReminderReconcileResult(
        scheduled: true,
        permissionGranted: true,
        nextTriggerTime: nextTime,
      );
    } catch (_) {
      return const ReminderReconcileResult(
        scheduled: false,
        permissionGranted: true,
        reason: 'Unable to schedule notification on this device.',
      );
    }
  }

  /// Computes the next reminder trigger time.
  /// Exposed as a pure helper so it can be unit-tested thoroughly.
  static tz.TZDateTime computeNextReminderDateTime({
    required tz.TZDateTime now,
    required int hour,
    required int minute,
    required bool hasSavedToday,
  }) {
    final todayScheduled = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (hasSavedToday || !todayScheduled.isAfter(now)) {
      return tz.TZDateTime(
        now.location,
        now.year,
        now.month,
        now.day + 1,
        hour,
        minute,
      );
    }

    return todayScheduled;
  }
}
