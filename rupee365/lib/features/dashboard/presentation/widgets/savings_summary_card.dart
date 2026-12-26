import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/enums/challenge_status.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../challenge/domain/entities/challenge_entity.dart';
import '../../../challenge/domain/entities/challenge_summary.dart';

/// Compact hero card showing savings progress, start date, target, remaining, and streak.
class SavingsSummaryCard extends StatelessWidget {
  const SavingsSummaryCard({
    super.key,
    required this.challenge,
    required this.summary,
    this.onTap,
  });

  final ChallengeEntity challenge;
  final ChallengeSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = challenge.currencyCode;
    final pctText = summary.progressPercentage == 0
        ? '0%'
        : summary.progressPercentage >= 100
        ? '100%'
        : '${summary.progressPercentage.toStringAsFixed(1)}%';

    final chipColor = switch (challenge.status) {
      ChallengeStatus.completed => AppColors.gold,
      ChallengeStatus.active => AppColors.limeGreen,
      ChallengeStatus.notStarted => Colors.white.withValues(alpha: 0.78),
    };
    final startDateLabel = challenge.startDate != null
        ? 'Started ${DateFormatter.formatMedium(challenge.startDate!)}'
        : 'Not started';

    final streakValue = summary.currentStreak == 1
        ? '1 day'
        : '${summary.currentStreak} days';
    final hasStreak = summary.currentStreak > 0;

    return AppCard(
      color: AppColors.forestGreen,
      borderColor: AppColors.forestGreen,
      padding: const EdgeInsets.all(AppDimensions.space16),
      elevation: 2,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Current Savings',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.space12,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 11,
                      color: chipColor,
                    ),
                    const SizedBox(width: AppDimensions.space6),
                    Text(
                      startDateLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: chipColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  CurrencyFormatter.format(
                    summary.currentSavings,
                    currencyCode: currency,
                  ),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
              ),
              if (summary.longestStreak > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Best ${summary.longestStreak}d',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.space12),
          AppProgressBar(
            value: summary.progressFraction,
            height: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
            foregroundColor: challenge.isCompleted
                ? AppColors.gold
                : AppColors.limeGreen,
          ),
          const SizedBox(height: AppDimensions.space6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$pctText completed',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.limeGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${summary.completedEntries} / ${challenge.challengeLength} entries',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space12,
              vertical: AppDimensions.space8,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _HeroMetric(
                      label: 'Target',
                      value: CurrencyFormatter.format(
                        summary.totalTarget,
                        currencyCode: currency,
                      ),
                    ),
                  ),
                  _verticalDivider(),
                  Expanded(
                    child: _HeroMetric(
                      label: 'Remaining',
                      value: CurrencyFormatter.format(
                        summary.remainingSavings,
                        currencyCode: currency,
                      ),
                      valueColor: AppColors.gold,
                    ),
                  ),
                  _verticalDivider(),
                  Expanded(
                    child: _HeroMetric(
                      label: 'Streak',
                      value: streakValue,
                      icon: Icons.local_fire_department_rounded,
                      iconColor: hasStreak
                          ? AppColors.gold
                          : Colors.white.withValues(alpha: 0.45),
                      valueColor: hasStreak
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.space8,
        vertical: 2,
      ),
      color: Colors.white.withValues(alpha: 0.14),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    this.valueColor = Colors.white,
    this.icon,
    this.iconColor,
  });

  final String label;
  final String value;
  final Color valueColor;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.65),
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: iconColor ?? valueColor),
              const SizedBox(width: 3),
            ],
            Flexible(
              child: Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
