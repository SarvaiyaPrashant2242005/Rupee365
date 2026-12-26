import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../providers/challenge_providers.dart';
import '../widgets/celebration_overlay.dart';

/// Celebratory screen shown when all numbers of a challenge have been saved.
class ChallengeCompletionScreen extends ConsumerWidget {
  const ChallengeCompletionScreen({super.key, required this.challengeId});

  final int challengeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeAsync = ref.watch(challengeByIdProvider(challengeId));
    final summary = ref.watch(challengeSummaryProvider(challengeId));
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.forestGreen,
      body: challengeAsync.when(
        loading: () => const AppLoading(),
        error: (err, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Error loading summary',
          message: '$err',
        ),
        data: (challenge) {
          if (challenge == null) {
            return AppEmptyState(
              icon: Icons.search_off_rounded,
              title: 'Challenge not found',
              message: 'Return to dashboard to view your challenges.',
              actionLabel: 'Back to Home',
              onAction: () => context.goNamed(RouteNames.dashboard),
            );
          }

          final totalSaved = summary?.currentSavings ?? challenge.targetAmount;
          final completedDate = challenge.completedAt ?? DateTime.now();
          final startDate = challenge.startDate ?? challenge.createdAt;
          final durationText = DateFormatter.formatDurationDays(
            startDate,
            completedDate,
          );

          return CelebrationOverlay(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.space24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.maxContentWidth,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold, width: 2),
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            size: 48,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.space24),
                        Text(
                          'Challenge Complete!',
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.space8),
                        Text(
                          'Congratulations on completing "${challenge.name}". Every small step added up!',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.space24),
                        AppCard(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderColor: Colors.white.withValues(alpha: 0.16),
                          padding: const EdgeInsets.all(AppDimensions.space20),
                          child: Column(
                            children: [
                              Text(
                                'Total Saved',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.space6),
                              Text(
                                CurrencyFormatter.format(
                                  totalSaved,
                                  currencyCode: challenge.currencyCode,
                                ),
                                style: theme.textTheme.displayLarge?.copyWith(
                                  color: AppColors.gold,
                                ),
                              ),
                              const SizedBox(height: AppDimensions.space16),
                              Divider(
                                color: Colors.white.withValues(alpha: 0.16),
                              ),
                              const SizedBox(height: AppDimensions.space12),
                              _SummaryRow(
                                label: 'Entries completed',
                                value:
                                    '${challenge.challengeLength} / ${challenge.challengeLength}',
                              ),
                              _SummaryRow(
                                label: 'Started on',
                                value: DateFormatter.formatMedium(startDate),
                              ),
                              _SummaryRow(
                                label: 'Completed on',
                                value: DateFormatter.formatMedium(
                                  completedDate,
                                ),
                              ),
                              _SummaryRow(
                                label: 'Duration',
                                value: durationText,
                              ),
                              if (summary != null && summary.longestStreak > 0)
                                _SummaryRow(
                                  label: 'Longest streak',
                                  value: summary.longestStreak == 1
                                      ? '1 day'
                                      : '${summary.longestStreak} days',
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimensions.space32),
                        AppButton(
                          label: 'Start a New Challenge',
                          icon: Icons.add_rounded,
                          onPressed: () {
                            context.goNamed(RouteNames.dashboard);
                            context.pushNamed(RouteNames.createChallenge);
                          },
                        ),
                        const SizedBox(height: AppDimensions.space12),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            minimumSize: const Size.fromHeight(
                              AppDimensions.buttonHeight,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppDimensions.radiusMedium,
                              ),
                            ),
                          ),
                          onPressed: () =>
                              context.goNamed(RouteNames.dashboard),
                          child: const Text('Back to Dashboard'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
