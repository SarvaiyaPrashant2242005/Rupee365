/// Centralized route names and path templates for GoRouter.
abstract final class RouteNames {
  static const String onboarding = 'onboarding';
  static const String onboardingPath = '/onboarding';

  static const String dashboard = 'dashboard';
  static const String dashboardPath = '/';

  static const String createChallenge = 'create-challenge';
  static const String createChallengePath = '/challenges/create';

  static const String challengesList = 'challenges';
  static const String challengesListPath = '/challenges';

  static const String challengeDetail = 'challenge-detail';
  static const String challengeDetailPath = '/challenges/:id';

  static const String challengeCompletion = 'challenge-completion';
  static const String challengeCompletionPath = '/challenges/:id/completed';

  static const String savingsHistory = 'savings-history';
  static const String savingsHistoryPath = '/history';

  static const String settings = 'settings';
  static const String settingsPath = '/settings';

  static const String notificationSettings = 'notification-settings';
  static const String notificationSettingsPath = '/settings/notifications';

  static const String about = 'about';
  static const String aboutPath = '/settings/about';
}
