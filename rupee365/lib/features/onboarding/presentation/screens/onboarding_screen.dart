import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/rupee365_logo.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_page_content.dart';

/// Explains the flexible Rupee365 savings challenge without forcing creation.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    (
      icon: Icons.grid_view_rounded,
      title: 'Pick any number, anytime',
      description:
          'Create a challenge of any length — 30, 100, 365, or your own custom number. Pick amounts in any order that suits your wallet.',
      highlightTitle: '365-Day Challenge Example',
      highlightValue: '₹66,795 Total',
      highlightCaption: '1 + 2 + 3 + ... + 365 = ₹66,795',
    ),
    (
      icon: Icons.event_available_rounded,
      title: 'No pressure, no missed penalties',
      description:
          'Save multiple numbers on a good day or skip a day completely. Your challenge only starts on your very first saving.',
      highlightTitle: 'Flexible Selection',
      highlightValue: '360 + 5 + 100 + 1 = ₹466',
      highlightCaption: 'Saved at your own pace, never forced sequentially.',
    ),
    (
      icon: Icons.offline_pin_rounded,
      title: '100% Private & Offline',
      description:
          'Rupee365 only tracks your savings progress locally on your device. No bank links, no accounts, and no real money transfers.',
      highlightTitle: 'Your Data Stays Yours',
      highlightValue: 'Local SQLite Storage',
      highlightCaption: 'Works seamlessly even without an internet connection.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishToDashboard() async {
    await ref.read(onboardingCompleteProvider.notifier).completeOnboarding();
    if (mounted) {
      context.goNamed(RouteNames.dashboard);
    }
  }

  Future<void> _finishToCreateChallenge() async {
    await ref.read(onboardingCompleteProvider.notifier).completeOnboarding();
    if (mounted) {
      context.goNamed(RouteNames.dashboard);
      context.pushNamed(RouteNames.createChallenge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLastPage = _currentPage == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.space20,
                    AppDimensions.space12,
                    AppDimensions.space12,
                    0,
                  ),
                  child: Row(
                    children: [
                      const Rupee365Logo(size: 36),
                      const SizedBox(width: AppDimensions.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              AppConstants.tagline,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: _finishToDashboard,
                        child: const Text('Skip'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _pages.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      final page = _pages[index];
                      return OnboardingPageContent(
                        icon: page.icon,
                        title: page.title,
                        description: page.description,
                        highlightTitle: page.highlightTitle,
                        highlightValue: page.highlightValue,
                        highlightCaption: page.highlightCaption,
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length, (index) {
                    final isActive = index == _currentPage;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: isActive ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.emeraldGreen
                            : theme.colorScheme.outline,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                      ),
                    );
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.space24),
                  child: isLastPage
                      ? Column(
                          children: [
                            AppButton(
                              label: 'Create Your First Challenge',
                              icon: Icons.add_rounded,
                              onPressed: _finishToCreateChallenge,
                            ),
                            const SizedBox(height: AppDimensions.space12),
                            AppButton(
                              label: 'Explore Dashboard First',
                              variant: AppButtonVariant.outlined,
                              onPressed: _finishToDashboard,
                            ),
                          ],
                        )
                      : AppButton(
                          label: 'Continue',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
