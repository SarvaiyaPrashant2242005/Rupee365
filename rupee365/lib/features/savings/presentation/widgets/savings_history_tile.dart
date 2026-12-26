import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/daily_savings_group.dart';
import '../../domain/entities/saving_entry_entity.dart';

/// Displays one local calendar date's grouped savings.
/// Entries within 18 hours can be undone; older entries are darkened and locked.
class SavingsHistoryTile extends StatelessWidget {
  const SavingsHistoryTile({
    super.key,
    required this.group,
    required this.currencyCode,
    required this.onDeleteEntry,
    this.now,
  });

  final DailySavingsGroup group;
  final String currencyCode;
  final ValueChanged<SavingEntryEntity> onDeleteEntry;

  /// Optional clock override for deterministic tests.
  final DateTime? now;

  String _formatRemaining(Duration duration) {
    if (duration.inHours >= 1) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m left';
    }
    final minutes = duration.inMinutes.clamp(1, 59);
    return '${minutes}m left';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final symbol = CurrencyFormatter.symbolFor(currencyCode);
    final dailyTotal = CurrencyFormatter.format(
      group.totalAmount,
      currencyCode: currencyCode,
    );
    final referenceNow = now ?? DateTime.now();
    final hasLockedEntries = group.entries.any(
      (entry) => !entry.canUndo(now: referenceNow),
    );
    final hasUnlockedEntries = group.entries.any(
      (entry) => entry.canUndo(now: referenceNow),
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormatter.formatRelativeDay(
                        group.date,
                        now: referenceNow,
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      '${DateFormatter.formatMedium(group.date)} • ${group.entryCount} ${group.entryCount == 1 ? 'entry' : 'entries'}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dailyTotal,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.emeraldGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('Daily total', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space12),
          const Divider(),
          const SizedBox(height: AppDimensions.space12),
          Wrap(
            spacing: AppDimensions.space8,
            runSpacing: AppDimensions.space8,
            children: group.entries.map((entry) {
              final unlocked = entry.canUndo(now: referenceNow);
              if (unlocked) {
                final remaining = _formatRemaining(
                  entry.remainingUndoTime(now: referenceNow),
                );
                return Tooltip(
                  message: 'Undo $symbol${entry.selectedNumber} ($remaining)',
                  child: InputChip(
                    label: Text('$symbol${entry.selectedNumber}'),
                    deleteIcon: const Icon(Icons.close_rounded, size: 16),
                    deleteButtonTooltipMessage:
                        'Undo $symbol${entry.selectedNumber}',
                    onDeleted: () => onDeleteEntry(entry),
                  ),
                );
              }

              // Darkened, non-removable locked chip after the 18-hour window.
              final lockedBg = isDark
                  ? Colors.black.withValues(alpha: 0.42)
                  : const Color(0xFFD5DCD6);
              final lockedBorder = isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : const Color(0xFFB7C2B9);
              final lockedText = isDark
                  ? Colors.white.withValues(alpha: 0.36)
                  : const Color(0xFF5D6960);

              return Tooltip(
                message: 'Locked — undo window (18h) expired',
                child: Material(
                  color: lockedBg,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusPill,
                    ),
                    onTap: () => context.showAppSnackBar(
                      'Locked — entries can only be undone within 18 hours of saving.',
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.space12,
                        vertical: AppDimensions.space8,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusPill,
                        ),
                        border: Border.all(color: lockedBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: lockedText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$symbol${entry.selectedNumber}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: lockedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (hasLockedEntries || hasUnlockedEntries) ...[
            const SizedBox(height: AppDimensions.space12),
            Row(
              children: [
                Icon(
                  hasUnlockedEntries
                      ? Icons.schedule_rounded
                      : Icons.lock_outline_rounded,
                  size: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    hasLockedEntries && !hasUnlockedEntries
                        ? 'Locked after 18 hours — cannot be undone.'
                        : hasLockedEntries
                        ? 'Some entries are locked after 18 hours.'
                        : 'You can undo these entries within 18 hours of saving.',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w400,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
