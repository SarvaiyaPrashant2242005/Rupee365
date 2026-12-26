import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_confirmation_dialog.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../savings/domain/entities/saving_entry_entity.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../../savings/presentation/widgets/savings_history_tile.dart';
import '../providers/challenge_providers.dart';

/// Detailed view for a single challenge showing summary metadata, streaks,
/// reminder controls, and a day-by-day savings log.
class ChallengeDetailScreen extends ConsumerWidget {
  const ChallengeDetailScreen({super.key, required this.challengeId});

  final int challengeId;

  Future<void> _confirmDeleteChallenge(
    BuildContext context,
    WidgetRef ref,
    String challengeName,
  ) async {
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: 'Delete Challenge?',
      message:
          'Delete "$challengeName" and all its saved entries permanently? This cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(deleteChallengeUseCaseProvider).call(challengeId);
      final currentActive = ref.read(activeChallengeIdProvider);
      if (currentActive == challengeId) {
        await ref
            .read(activeChallengeIdProvider.notifier)
            .setActiveChallenge(null);
      }
      ref.read(pendingSelectionProvider.notifier).clear();
      await ref.read(notificationSettingsProvider.notifier).reconcile();

      if (!context.mounted) return;
      context.showAppSnackBar('Deleted "$challengeName".');
      context.goNamed(RouteNames.challengesList);
    } on AppException catch (e) {
      if (context.mounted) context.showAppSnackBar(e.message, isError: true);
    }
  }

  Future<void> _confirmDeleteEntry(
    BuildContext context,
    WidgetRef ref,
    SavingEntryEntity entry,
    String currencyCode,
  ) async {
    final formatted = CurrencyFormatter.format(
      entry.selectedNumber,
      currencyCode: currencyCode,
    );
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: 'Remove $formatted?',
      message:
          'Number ${entry.selectedNumber} will be restored to your available grid and all savings totals will be recalculated.',
      confirmLabel: 'Remove',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(deleteSavingEntryUseCaseProvider).call(entry.id);
      await ref.read(notificationSettingsProvider.notifier).reconcile();
      if (context.mounted) {
        context.showAppSnackBar(
          'Removed $formatted and restored number ${entry.selectedNumber} to the grid.',
        );
      }
    } on AppException catch (e) {
      if (context.mounted) context.showAppSnackBar(e.message, isError: true);
    } catch (_) {
      if (context.mounted) {
        context.showAppSnackBar(
          'Unable to delete entry. Please try again.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeAsync = ref.watch(challengeByIdProvider(challengeId));

    return challengeAsync.when(
      loading: () => const Scaffold(
        appBar: AppAppBar(title: 'Challenge Details'),
        body: AppLoading(),
      ),
      error: (err, _) => Scaffold(
        appBar: const AppAppBar(title: 'Challenge Details'),
        body: AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Error loading challenge',
          message: '$err',
        ),
      ),
      data: (challenge) {
        if (challenge == null) {
          return Scaffold(
            appBar: const AppAppBar(title: 'Challenge Details'),
            body: AppEmptyState(
              icon: Icons.search_off_rounded,
              title: 'Challenge not found',
              message: 'This challenge may have been deleted.',
              actionLabel: 'Go Back',
              onAction: () => context.pop(),
            ),
          );
        }

        final summary = ref.watch(challengeSummaryProvider(challenge.id));
        final groupedHistory = ref.watch(
          groupedSavingsHistoryProvider(challenge.id),
        );

        return Scaffold(
          appBar: AppAppBar(
            title: challenge.name,
            subtitle:
                '${challenge.challengeLength} days • ${challenge.status.label}',
            actions: [
              IconButton(
                tooltip: 'Delete challenge',
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () =>
                    _confirmDeleteChallenge(context, ref, challenge.name),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              0,
              AppDimensions.space12,
              0,
              AppDimensions.space32,
            ),
            children: [
              AppResponsiveContainer(
                maxWidth: 820,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (summary != null)
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  CurrencyFormatter.format(
                                    summary.currentSavings,
                                    currencyCode: challenge.currencyCode,
                                  ),
                                  style: context.textTheme.headlineMedium
                                      ?.copyWith(color: AppColors.emeraldGreen),
                                ),
                                Text(
                                  '${summary.progressPercentage.toStringAsFixed(1)}%',
                                  style: context.textTheme.titleMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppDimensions.space4),
                            Text(
                              'of ${CurrencyFormatter.format(summary.totalTarget, currencyCode: challenge.currencyCode)} target • ${CurrencyFormatter.format(summary.remainingSavings, currencyCode: challenge.currencyCode)} remaining',
                              style: context.textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppDimensions.space12),
                            AppProgressBar(
                              value: summary.progressFraction,
                              height: 10,
                            ),
                            const SizedBox(height: AppDimensions.space12),
                            const Divider(),
                            const SizedBox(height: AppDimensions.space8),
                            _DetailRow(
                              label: 'Created on',
                              value: DateFormatter.formatMedium(
                                challenge.createdAt,
                              ),
                            ),
                            _DetailRow(
                              label: 'Started on',
                              value: challenge.startDate != null
                                  ? DateFormatter.formatMedium(
                                      challenge.startDate!,
                                    )
                                  : 'Starts on first saving',
                            ),
                            if (challenge.completedAt != null)
                              _DetailRow(
                                label: 'Completed on',
                                value: DateFormatter.formatMedium(
                                  challenge.completedAt!,
                                ),
                              ),
                            _DetailRow(
                              label: 'Completed entries',
                              value:
                                  '${summary.completedEntries} / ${challenge.challengeLength}',
                            ),
                            _DetailRow(
                              label: 'Current streak',
                              value: summary.currentStreak == 1
                                  ? '1 day'
                                  : '${summary.currentStreak} days',
                            ),
                            _DetailRow(
                              label: 'Longest streak',
                              value: summary.longestStreak == 1
                                  ? '1 day'
                                  : '${summary.longestStreak} days',
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: AppDimensions.space12),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.space16,
                        vertical: AppDimensions.space4,
                      ),
                      child: SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Challenge Reminders',
                          style: context.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Default time: ${DateFormatter.formatHourMinute(challenge.reminderHour, challenge.reminderMinute)}',
                          style: context.textTheme.bodySmall,
                        ),
                        value: challenge.reminderEnabled,
                        onChanged: (enabled) async {
                          await ref
                              .read(updateChallengeReminderUseCaseProvider)
                              .call(
                                challengeId: challenge.id,
                                enabled: enabled,
                                hour: challenge.reminderHour,
                                minute: challenge.reminderMinute,
                              );
                          await ref
                              .read(notificationSettingsProvider.notifier)
                              .reconcile();
                        },
                      ),
                    ),
                    if (challenge.isCompleted) ...[
                      const SizedBox(height: AppDimensions.space12),
                      AppButton(
                        label: 'View Completion Summary',
                        icon: Icons.emoji_events_rounded,
                        onPressed: () => context.pushNamed(
                          RouteNames.challengeCompletion,
                          pathParameters: {'id': '${challenge.id}'},
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimensions.space24),
                    Row(
                      children: [
                        Text(
                          'Daily Savings',
                          style: context.textTheme.titleMedium,
                        ),
                        const Spacer(),
                        if (groupedHistory.isNotEmpty)
                          Text(
                            '${groupedHistory.length} ${groupedHistory.length == 1 ? 'day' : 'days'} recorded',
                            style: context.textTheme.bodySmall,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.space12),
                    if (groupedHistory.isEmpty)
                      AppCard(
                        padding: const EdgeInsets.all(AppDimensions.space20),
                        child: Row(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: AppDimensions.space12),
                            Expanded(
                              child: Text(
                                'No savings recorded yet. Go to Home and select numbers to log your first day.',
                                style: context.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...groupedHistory.map(
                        (group) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.space12,
                          ),
                          child: SavingsHistoryTile(
                            group: group,
                            currencyCode: challenge.currencyCode,
                            onDeleteEntry: (entry) => _confirmDeleteEntry(
                              context,
                              ref,
                              entry,
                              challenge.currencyCode,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
