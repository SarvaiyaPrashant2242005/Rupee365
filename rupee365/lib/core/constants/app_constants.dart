/// Application-wide constants and configuration defaults.
abstract final class AppConstants {
  static const String appName = 'Rupee365';
  static const String tagline = 'Save a little. Achieve a lot.';
  static const String appVersion = '1.0.0';

  // Challenge constraints
  static const int minChallengeLength = 1;
  static const int maxChallengeLength = 3650;
  static const int defaultChallengeLength = 365;
  static const List<int> challengePresets = [30, 50, 100, 180, 365];
  static const Duration undoWindow = Duration(hours: 18);

  // Currency defaults
  static const String defaultCurrencyCode = 'INR';

  // Notification defaults
  static const int defaultReminderHour = 20; // 8:00 PM
  static const int defaultReminderMinute = 0;
  static const int dailyReminderNotificationId = 1001;
  static const String notificationChannelId = 'rupee365_daily_reminder';
  static const String notificationChannelName = 'Daily Savings Reminders';
  static const String notificationChannelDescription =
      'Gentle daily reminders when you have not logged a saving today.';

  static const String missedDayReminderTitle = 'Rupee365 Reminder';
  static const String missedDayReminderBody =
      'Your savings challenge is waiting! Have you saved anything today? Even a small amount counts.';

  // SharedPreferences keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyThemeMode = 'theme_mode';
  static const String keyDefaultCurrency = 'default_currency';
  static const String keyActiveChallengeId = 'active_challenge_id';
  static const String keyRemindersEnabled = 'reminders_enabled';
  static const String keyReminderHour = 'reminder_hour';
  static const String keyReminderMinute = 'reminder_minute';
}
