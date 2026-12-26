import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../features/challenge/presentation/screens/challenge_completion_screen.dart';
import '../../features/challenge/presentation/screens/challenge_detail_screen.dart';
import '../../features/challenge/presentation/screens/challenges_list_screen.dart';
import '../../features/challenge/presentation/screens/create_challenge_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/notifications/presentation/screens/notification_settings_screen.dart';
import '../../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/savings/presentation/screens/savings_history_screen.dart';
import '../../features/settings/presentation/screens/about_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/widgets/app_responsive_container.dart';
import '../../shared/widgets/rupee365_logo.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final onboardingComplete = ref.watch(onboardingCompleteProvider);

  return GoRouter(
    initialLocation: onboardingComplete
        ? RouteNames.dashboardPath
        : RouteNames.onboardingPath,
    redirect: (context, state) {
      final isOnboarding = state.matchedLocation == RouteNames.onboardingPath;
      if (!onboardingComplete && !isOnboarding) {
        return RouteNames.onboardingPath;
      }
      if (onboardingComplete && isOnboarding) {
        return RouteNames.dashboardPath;
      }
      return null;
    },
    routes: [
      GoRoute(
        name: RouteNames.onboarding,
        path: RouteNames.onboardingPath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShellScaffold(child: child),
        routes: [
          GoRoute(
            name: RouteNames.dashboard,
            path: RouteNames.dashboardPath,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            name: RouteNames.savingsHistory,
            path: RouteNames.savingsHistoryPath,
            pageBuilder: (context, state) {
              final challengeId = int.tryParse(
                state.uri.queryParameters['challengeId'] ?? '',
              );
              return NoTransitionPage(
                child: SavingsHistoryScreen(initialChallengeId: challengeId),
              );
            },
          ),
          GoRoute(
            name: RouteNames.challengesList,
            path: RouteNames.challengesListPath,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ChallengesListScreen()),
          ),
          GoRoute(
            name: RouteNames.settings,
            path: RouteNames.settingsPath,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        name: RouteNames.createChallenge,
        path: RouteNames.createChallengePath,
        builder: (context, state) => const CreateChallengeScreen(),
      ),
      GoRoute(
        name: RouteNames.challengeDetail,
        path: RouteNames.challengeDetailPath,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return ChallengeDetailScreen(challengeId: id);
        },
      ),
      GoRoute(
        name: RouteNames.challengeCompletion,
        path: RouteNames.challengeCompletionPath,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? -1;
          return ChallengeCompletionScreen(challengeId: id);
        },
      ),
      GoRoute(
        name: RouteNames.notificationSettings,
        path: RouteNames.notificationSettingsPath,
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        name: RouteNames.about,
        path: RouteNames.aboutPath,
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
});

class _MainShellScaffold extends StatelessWidget {
  const _MainShellScaffold({required this.child});

  final Widget child;

  static const _destinations = [
    (
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
      label: 'Home',
    ),
    (
      icon: Icons.history_rounded,
      selectedIcon: Icons.history_rounded,
      label: 'History',
    ),
    (
      icon: Icons.flag_outlined,
      selectedIcon: Icons.flag_rounded,
      label: 'Challenges',
    ),
    (
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: 'Settings',
    ),
  ];

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith(RouteNames.savingsHistoryPath)) return 1;
    if (location.startsWith(RouteNames.challengesListPath)) return 2;
    if (location.startsWith(RouteNames.settingsPath)) return 3;
    return 0;
  }

  void _onDestinationSelected(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.goNamed(RouteNames.dashboard);
      case 1:
        context.goNamed(RouteNames.savingsHistory);
      case 2:
        context.goNamed(RouteNames.challengesList);
      case 3:
        context.goNamed(RouteNames.settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= AppBreakpoints.rail;
    final extendedRail = width >= 1180;
    final selectedIndex = _selectedIndex(context);
    final theme = Theme.of(context);

    if (useRail) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extendedRail,
              backgroundColor: theme.colorScheme.surface,
              indicatorColor: theme.colorScheme.primaryContainer,
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) =>
                  _onDestinationSelected(context, index),
              leading: Padding(
                padding: EdgeInsets.fromLTRB(
                  extendedRail ? AppDimensions.space12 : 0,
                  AppDimensions.space16,
                  extendedRail ? AppDimensions.space12 : 0,
                  AppDimensions.space20,
                ),
                child: Column(
                  crossAxisAlignment: extendedRail
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Rupee365Logo(size: 40),
                        if (extendedRail) ...[
                          const SizedBox(width: AppDimensions.space12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                'Savings Tracker',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppDimensions.space16),
                    if (extendedRail)
                      SizedBox(
                        width: 196,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.emeraldGreen,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                          ),
                          onPressed: () =>
                              context.pushNamed(RouteNames.createChallenge),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New Challenge'),
                        ),
                      )
                    else
                      IconButton.filled(
                        tooltip: 'New Challenge',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.emeraldGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () =>
                            context.pushNamed(RouteNames.createChallenge),
                        icon: const Icon(Icons.add_rounded),
                      ),
                  ],
                ),
              ),
              destinations: _destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            VerticalDivider(
              width: 1,
              thickness: 1,
              color: theme.colorScheme.outline,
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) =>
            _onDestinationSelected(context, index),
        destinations: _destinations
            .map(
              (d) => NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
            )
            .toList(),
      ),
    );
  }
}
