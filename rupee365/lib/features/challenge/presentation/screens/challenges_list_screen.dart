import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/challenge_status.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../domain/entities/challenge_entity.dart';
import '../../domain/entities/challenge_summary.dart';
import '../providers/challenge_providers.dart';

/// Lists all active, not-started, and completed challenges.
class ChallengesListScreen extends ConsumerWidget {
  const ChallengesListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengesAsync = ref.watch(challengesListProvider);
    final activeId = ref.watch(currentDashboardChallengeProvider)?.id;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Challenges',
        subtitle: 'Manage multiple savings goals',
        actions: [
          IconButton(
            tooltip: 'Create challenge',
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.pushNamed(RouteNames.createChallenge),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(RouteNames.createChallenge),
        backgroundColor: AppColors.forestGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Challenge'),
      ),
      body: challengesAsync.when(
        loading: () => const AppLoading(message: 'Loading challenges...'),
        error: (err, _) => AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Failed to load challenges',
          message: '$err',
        ),
        data: (challenges) {
          if (challenges.isEmpty) {
            return AppEmptyState(
              icon: Icons.flag_outlined,
              title: 'No challenges yet',
              message:
                  'Create your first flexible savings challenge — choose any length from 1 to 3,650 days.',
              actionLabel: 'Create Challenge',
              actionIcon: Icons.add_rounded,
              onAction: () => context.pushNamed(RouteNames.createChallenge),
            );
          }

          final activeList = challenges
              .where((c) => !c.isCompleted)
              .toList(growable: false);
          final completedList = challenges
              .where((c) => c.isCompleted)
              .toList(growable: false);

          Widget buildSection(String title, List<ChallengeEntity> items) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final twoCols = constraints.maxWidth >= 700;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.textTheme.titleMedium),
                    const SizedBox(height: AppDimensions.space12),
                    if (!twoCols)
                      ...items.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.space12,
                          ),
                          child: _ChallengeListCard(
                            challenge: c,
                            isSelected: c.id == activeId,
                          ),
                        ),
                      )
                    else
                      Wrap(
                        spacing: AppDimensions.space16,
                        runSpacing: AppDimensions.space16,
                        children: items.map((c) {
                          final cardWidth =
                              (constraints.maxWidth - AppDimensions.space16) /
                              2;
                          return SizedBox(
                            width: cardWidth,
                            child: _ChallengeListCard(
                              challenge: c,
                              isSelected: c.id == activeId,
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                );
              },
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(0, AppDimensions.space12, 0, 96),
            children: [
              AppResponsiveContainer(
                maxWidth: 960,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (activeList.isNotEmpty)
                      buildSection(
                        'In Progress & Ready (${activeList.length})',
                        activeList,
                      ),
                    if (activeList.isNotEmpty && completedList.isNotEmpty)
                      const SizedBox(height: AppDimensions.space20),
                    if (completedList.isNotEmpty)
                      buildSection(
                        'Completed (${completedList.length})',
                        completedList,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChallengeListCard extends ConsumerWidget {
  const _ChallengeListCard({required this.challenge, required this.isSelected});

  final ChallengeEntity challenge;
  final bool isSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final summary =
        ref.watch(challengeSummaryProvider(challenge.id)) ??
        ChallengeSummary.empty(
          totalTarget: challenge.targetAmount,
          length: challenge.challengeLength,
        );

    final badgeColor = switch (challenge.status) {
      ChallengeStatus.completed => AppColors.gold,
      ChallengeStatus.active => AppColors.emeraldGreen,
      ChallengeStatus.notStarted => theme.colorScheme.onSurfaceVariant,
    };

    return AppCard(
      borderColor: isSelected
          ? AppColors.emeraldGreen
          : theme.colorScheme.outline,
      onTap: () {
        ref
            .read(activeChallengeIdProvider.notifier)
            .setActiveChallenge(challenge.id);
        context.pushNamed(
          RouteNames.challengeDetail,
          pathParameters: {'id': '${challenge.id}'},
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  challenge.name,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.space8,
                  vertical: AppDimensions.space4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Text(
                  challenge.status.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space8),
          Text(
            '${CurrencyFormatter.format(summary.currentSavings, currencyCode: challenge.currencyCode)} of ${CurrencyFormatter.format(summary.totalTarget, currencyCode: challenge.currencyCode)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimensions.space8),
          AppProgressBar(
            value: summary.progressFraction,
            height: 8,
            foregroundColor: challenge.isCompleted
                ? AppColors.gold
                : AppColors.emeraldGreen,
          ),
          const SizedBox(height: AppDimensions.space8),
          Row(
            children: [
              Text(
                '${summary.completedEntries}/${challenge.challengeLength} numbers',
                style: theme.textTheme.bodySmall,
              ),
              if (summary.currentStreak > 0) ...[
                const SizedBox(width: AppDimensions.space8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.space6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${summary.currentStreak}d',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              Text(
                challenge.startDate != null
                    ? 'Started ${DateFormatter.formatMedium(challenge.startDate!)}'
                    : 'Not started yet',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
