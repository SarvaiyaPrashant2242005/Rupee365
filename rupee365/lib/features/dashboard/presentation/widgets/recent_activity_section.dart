import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../savings/domain/entities/daily_savings_group.dart';

/// Refined, fintech-grade recent daily savings activity list.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    super.key,
    required this.groups,
    required this.currencyCode,
    required this.onSeeAll,
  });

  final List<DailySavingsGroup> groups;
  final String currencyCode;
  final VoidCallback onSeeAll;

  static final DateFormat _monthFormat = DateFormat('MMM');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = groups.take(3).toList();
    final symbol = CurrencyFormatter.symbolFor(currencyCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.space8),
          child: Row(
            children: [
              Text('Recent Activity', style: theme.textTheme.titleMedium),
              const Spacer(),
              if (groups.isNotEmpty)
                InkWell(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.radiusSmall,
                  ),
                  onTap: onSeeAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.space8,
                      vertical: AppDimensions.space4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'See All',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.emeraldGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppColors.emeraldGreen,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (recent.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppDimensions.space12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                  ),
                  child: Icon(
                    Icons.savings_outlined,
                    size: 19,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppDimensions.space12),
                Expanded(
                  child: Text(
                    'No activity yet. Tap any number below to log your first saving.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: List.generate(recent.length, (index) {
                final group = recent[index];
                final visibleEntries = group.entries.take(4).toList();
                final overflowCount =
                    group.entries.length - visibleEntries.length;
                final month = _monthFormat.format(group.date).toUpperCase();
                final day = group.date.day.toString().padLeft(2, '0');

                return Column(
                  children: [
                    InkWell(
                      onTap: onSeeAll,
                      borderRadius: BorderRadius.vertical(
                        top: index == 0
                            ? const Radius.circular(AppDimensions.radiusLarge)
                            : Radius.zero,
                        bottom: index == recent.length - 1
                            ? const Radius.circular(AppDimensions.radiusLarge)
                            : Radius.zero,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.space12,
                          vertical: AppDimensions.space12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Compact calendar date badge
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer
                                    .withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMedium,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    month,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    day,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color:
                                          theme.colorScheme.onPrimaryContainer,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppDimensions.space12),
                            // Date title + entry count + number pills
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        DateFormatter.formatRelativeDay(
                                          group.date,
                                        ),
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(
                                        width: AppDimensions.space6,
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: theme
                                              .colorScheme
                                              .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            AppDimensions.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          '${group.entryCount} ${group.entryCount == 1 ? 'entry' : 'entries'}',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                fontSize: 10,
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 5,
                                    runSpacing: 4,
                                    children: [
                                      ...visibleEntries.map(
                                        (entry) => _NumberPill(
                                          label:
                                              '$symbol${entry.selectedNumber}',
                                        ),
                                      ),
                                      if (overflowCount > 0)
                                        _NumberPill(
                                          label: '+$overflowCount',
                                          muted: true,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppDimensions.space8),
                            // Right-aligned amount + subtle caption
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '+${CurrencyFormatter.format(group.totalAmount, currencyCode: currencyCode)}',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: AppColors.emeraldGreen,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Saved',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (index < recent.length - 1) const Divider(indent: 68),
                  ],
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _NumberPill extends StatelessWidget {
  const _NumberPill({required this.label, this.muted = false});

  final String label;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: muted
            ? theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.65),
          width: 0.8,
        ),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: muted
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
