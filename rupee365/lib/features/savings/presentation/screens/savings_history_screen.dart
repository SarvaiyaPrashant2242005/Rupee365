import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_confirmation_dialog.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../../challenge/presentation/providers/challenge_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../domain/entities/saving_entry_entity.dart';
import '../providers/savings_providers.dart';
import '../widgets/savings_history_tile.dart';

/// Displays date-grouped savings history with undo/delete confirmation.
class SavingsHistoryScreen extends ConsumerStatefulWidget {
  const SavingsHistoryScreen({super.key, this.initialChallengeId});

  final int? initialChallengeId;

  @override
  ConsumerState<SavingsHistoryScreen> createState() =>
      _SavingsHistoryScreenState();
}

class _SavingsHistoryScreenState extends ConsumerState<SavingsHistoryScreen> {
  int? _selectedChallengeId;

  @override
  void initState() {
    super.initState();
    _selectedChallengeId = widget.initialChallengeId;
  }

  Future<void> _confirmDeleteEntry(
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
    if (!confirmed || !mounted) return;

    try {
      await ref.read(deleteSavingEntryUseCaseProvider).call(entry.id);
      await ref.read(notificationSettingsProvider.notifier).reconcile();
      if (mounted) {
        context.showAppSnackBar(
          'Removed $formatted and restored number ${entry.selectedNumber} to the grid.',
        );
      }
    } on AppException catch (e) {
      if (mounted) context.showAppSnackBar(e.message, isError: true);
    } catch (_) {
      if (mounted) {
        context.showAppSnackBar(
          'Unable to delete entry. Please try again.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final challengesAsync = ref.watch(challengesListProvider);

    return challengesAsync.when(
      loading: () => const Scaffold(
        appBar: AppAppBar(title: 'Savings History'),
        body: AppLoading(),
      ),
      error: (err, _) => Scaffold(
        appBar: const AppAppBar(title: 'Savings History'),
        body: AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Could not load history',
          message: '$err',
        ),
      ),
      data: (challenges) {
        if (challenges.isEmpty) {
          return Scaffold(
            appBar: const AppAppBar(title: 'Savings History'),
            body: AppEmptyState(
              icon: Icons.history_rounded,
              title: 'No savings history yet',
              message:
                  'Create a challenge and select numbers to start tracking your savings log.',
              actionLabel: 'Create Challenge',
              actionIcon: Icons.add_rounded,
              onAction: () => context.pushNamed(RouteNames.createChallenge),
            ),
          );
        }

        final fallbackId =
            ref.watch(currentDashboardChallengeProvider)?.id ??
            challenges.first.id;
        final resolvedId = challenges.any((c) => c.id == _selectedChallengeId)
            ? _selectedChallengeId!
            : fallbackId;
        final challenge = challenges.firstWhere((c) => c.id == resolvedId);
        final groups = ref.watch(groupedSavingsHistoryProvider(challenge.id));
        final summary = ref.watch(challengeSummaryProvider(challenge.id));

        return Scaffold(
          appBar: AppAppBar(title: 'Savings History', subtitle: challenge.name),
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
                    if (challenges.length > 1) ...[
                      DropdownButtonFormField<int>(
                        initialValue: challenge.id,
                        decoration: const InputDecoration(
                          labelText: 'Challenge',
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.space12,
                            vertical: AppDimensions.space12,
                          ),
                        ),
                        items: challenges.map((c) {
                          return DropdownMenuItem<int>(
                            value: c.id,
                            child: Text(
                              '${c.name} (${c.challengeLength} days)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedChallengeId = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppDimensions.space16),
                    ],
                    if (challenge.isActive &&
                        summary != null &&
                        !summary.hasSavedToday)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppDimensions.space12,
                        ),
                        child: AppCard(
                          color: context.colorScheme.secondaryContainer,
                          child: Row(
                            children: [
                              Icon(
                                Icons.event_note_rounded,
                                color: context.colorScheme.onSecondaryContainer,
                              ),
                              const SizedBox(width: AppDimensions.space12),
                              Expanded(
                                child: Text(
                                  'Today: No savings recorded yet. Pick any available number when ready — no penalty!',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context
                                        .colorScheme
                                        .onSecondaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (groups.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.space40,
                        ),
                        child: AppEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No entries recorded',
                          message:
                              'When you select numbers in "${challenge.name}", they will appear here grouped by date.',
                        ),
                      )
                    else ...[
                      Text(
                        '${groups.length} saving ${groups.length == 1 ? 'day' : 'days'} recorded • Undo available for 18 hours',
                        style: context.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppDimensions.space12),
                      ...groups.map(
                        (group) => Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.space12,
                          ),
                          child: SavingsHistoryTile(
                            group: group,
                            currencyCode: challenge.currencyCode,
                            onDeleteEntry: (entry) => _confirmDeleteEntry(
                              entry,
                              challenge.currencyCode,
                            ),
                          ),
                        ),
                      ),
                    ],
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
