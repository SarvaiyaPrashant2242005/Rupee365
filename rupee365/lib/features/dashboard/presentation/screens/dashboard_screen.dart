import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_confirmation_dialog.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../../../shared/widgets/rupee365_logo.dart';
import '../../../challenge/domain/entities/challenge_entity.dart';
import '../../../challenge/domain/entities/challenge_summary.dart';
import '../../../challenge/presentation/providers/challenge_providers.dart';
import '../../../challenge/presentation/widgets/challenge_number_grid.dart';
import '../../../challenge/presentation/widgets/number_selection_sheet.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../savings/domain/entities/saving_entry_entity.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../../savings/presentation/widgets/selected_amount_summary.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/challenge_switcher_sheet.dart';
import '../widgets/recent_activity_section.dart';
import '../widgets/savings_summary_card.dart';

/// Main Rupee365 dashboard with responsive mobile and desktop/web layouts.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _confirmPendingSelection(
    BuildContext context,
    WidgetRef ref,
    ChallengeEntity challenge,
  ) async {
    final pending = ref
        .read(pendingSelectionProvider.notifier)
        .forChallenge(challenge.id);
    if (pending.isEmpty) return;

    await NumberSelectionSheet.show(
      context: context,
      selectedNumbers: pending.sortedList,
      currencyCode: challenge.currencyCode,
      isFirstSaving: challenge.startDate == null,
      onConfirm: (numbers, savedDate) async {
        try {
          final result = await ref
              .read(saveSelectedNumbersUseCaseProvider)
              .call(
                challengeId: challenge.id,
                numbers: numbers,
                savedAt: savedDate,
              );
          ref.read(pendingSelectionProvider.notifier).clear();
          await ref.read(notificationSettingsProvider.notifier).reconcile();

          if (!context.mounted) return;
          if (result.didCompleteChallenge) {
            context.pushNamed(
              RouteNames.challengeCompletion,
              pathParameters: {'id': '${challenge.id}'},
            );
          } else {
            final total = numbers.fold<int>(0, (sum, n) => sum + n);
            context.showAppSnackBar(
              result.didStartChallenge
                  ? 'Challenge started! Saved ${CurrencyFormatter.format(total, currencyCode: challenge.currencyCode)}.'
                  : 'Saved ${CurrencyFormatter.format(total, currencyCode: challenge.currencyCode)} (${numbers.length} ${numbers.length == 1 ? 'entry' : 'entries'}).',
            );
          }
        } on AppException catch (e) {
          if (context.mounted) {
            context.showAppSnackBar(e.message, isError: true);
          }
        } catch (_) {
          if (context.mounted) {
            context.showAppSnackBar(
              'Could not save your selection. Please try again.',
              isError: true,
            );
          }
        }
      },
    );
  }

  void _openSwitcher(
    BuildContext context,
    WidgetRef ref,
    List<ChallengeEntity> challenges,
    ChallengeEntity current,
  ) {
    ChallengeSwitcherSheet.show(
      context: context,
      challenges: challenges,
      selectedChallengeId: current.id,
      onSelect: (selected) {
        ref.read(pendingSelectionProvider.notifier).clear();
        ref
            .read(activeChallengeIdProvider.notifier)
            .setActiveChallenge(selected.id);
      },
      onCreateNew: () => context.pushNamed(RouteNames.createChallenge),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengesAsync = ref.watch(challengesListProvider);

    return challengesAsync.when(
      loading: () => const Scaffold(
        appBar: AppAppBar(title: AppConstants.appName),
        body: AppLoading(message: 'Loading your savings...'),
      ),
      error: (err, _) => Scaffold(
        appBar: const AppAppBar(title: AppConstants.appName),
        body: AppEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Could not load data',
          message: 'Please restart Rupee365. Error: $err',
        ),
      ),
      data: (challenges) {
        if (challenges.isEmpty) {
          return Scaffold(
            appBar: const AppAppBar(
              leading: Padding(
                padding: EdgeInsets.only(left: AppDimensions.space12),
                child: Center(child: Rupee365Logo(size: 34)),
              ),
              title: AppConstants.appName,
              subtitle: AppConstants.tagline,
            ),
            body: AppEmptyState(
              icon: Icons.savings_outlined,
              title: 'Start your first challenge',
              message:
                  'Choose 30, 50, 100, 180, 365 days — or any custom length. Pick numbers in any order whenever you have spare cash.',
              actionLabel: 'Create Challenge',
              actionIcon: Icons.add_rounded,
              onAction: () => context.pushNamed(RouteNames.createChallenge),
            ),
          );
        }

        final challenge = ref.watch(currentDashboardChallengeProvider)!;
        final summary =
            ref.watch(challengeSummaryProvider(challenge.id)) ??
            ChallengeSummary.empty(
              totalTarget: challenge.targetAmount,
              length: challenge.challengeLength,
            );
        final savedNumbers = ref.watch(savedNumbersSetProvider(challenge.id));
        final entries =
            ref.watch(challengeEntriesProvider(challenge.id)).value ??
            const <SavingEntryEntity>[];
        final now = DateTime.now();
        final entryByNumber = <int, SavingEntryEntity>{
          for (final e in entries) e.selectedNumber: e,
        };
        final lockedNumbers = <int>{
          for (final e in entries)
            if (!e.canUndo(now: now)) e.selectedNumber,
        };
        final groupedHistory = ref.watch(
          groupedSavingsHistoryProvider(challenge.id),
        );
        final filter = ref.watch(numberFilterProvider);
        final pendingState = ref.watch(pendingSelectionProvider);
        final pendingNumbers = pendingState.challengeId == challenge.id
            ? pendingState.numbers
            : const <int>{};
        final pendingTotal = pendingState.challengeId == challenge.id
            ? pendingState.totalAmount
            : 0;

        final screenWidth = MediaQuery.sizeOf(context).width;
        final isDesktop = screenWidth >= AppBreakpoints.desktop;
        final bottomClearance = pendingNumbers.isNotEmpty
            ? 124.0
            : AppDimensions.space32;

        Future<void> handleToggle(int number) async {
          if (savedNumbers.contains(number)) {
            final entry = entryByNumber[number];
            if (entry == null) return;
            final formatted = CurrencyFormatter.format(
              number,
              currencyCode: challenge.currencyCode,
            );
            if (!entry.canUndo()) {
              context.showAppSnackBar(
                '$formatted is locked — entries can only be undone within 18 hours of saving.',
              );
              return;
            }
            final confirmed = await AppConfirmationDialog.show(
              context: context,
              title: 'Undo $formatted?',
              message:
                  'Remove $formatted and return number $number back to your available grid?',
              confirmLabel: 'Undo',
              isDestructive: true,
            );
            if (!confirmed || !context.mounted) return;
            try {
              await ref.read(deleteSavingEntryUseCaseProvider).call(entry.id);
              await ref.read(notificationSettingsProvider.notifier).reconcile();
              if (context.mounted) {
                context.showAppSnackBar(
                  'Undid $formatted — number $number is available again.',
                );
              }
            } on AppException catch (e) {
              if (context.mounted) {
                context.showAppSnackBar(e.message, isError: true);
              }
            }
            return;
          }
          // Tapping an available number selects it; tapping a pending number again deselects it.
          ref
              .read(pendingSelectionProvider.notifier)
              .toggleNumber(challengeId: challenge.id, number: number);
        }

        final overviewChildren = [
          SavingsSummaryCard(
            challenge: challenge,
            summary: summary,
            onTap: () => context.pushNamed(
              RouteNames.challengeDetail,
              pathParameters: {'id': '${challenge.id}'},
            ),
          ),
          if (challenge.isCompleted) ...[
            const SizedBox(height: AppDimensions.space12),
            AppButton(
              label: 'View Celebration & Summary',
              icon: Icons.emoji_events_rounded,
              onPressed: () => context.pushNamed(
                RouteNames.challengeCompletion,
                pathParameters: {'id': '${challenge.id}'},
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.space16),
          RecentActivitySection(
            groups: groupedHistory,
            currencyCode: challenge.currencyCode,
            onSeeAll: () => context.goNamed(
              RouteNames.savingsHistory,
              queryParameters: {'challengeId': '${challenge.id}'},
            ),
          ),
        ];

        final gridSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Savings Grid (1–${challenge.challengeLength})',
                    style: context.textTheme.titleMedium,
                  ),
                ),
                if (!challenge.isCompleted)
                  Text('Tap any number', style: context.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: AppDimensions.space12),
            ChallengeNumberGrid(
              challengeLength: challenge.challengeLength,
              currencyCode: challenge.currencyCode,
              savedNumbers: savedNumbers,
              lockedNumbers: lockedNumbers,
              pendingNumbers: pendingNumbers,
              isChallengeCompleted: challenge.isCompleted,
              filter: filter,
              shrinkWrap: true,
              onFilterChanged: (next) =>
                  ref.read(numberFilterProvider.notifier).setFilter(next),
              onToggleNumber: handleToggle,
            ),
          ],
        );

        return Scaffold(
          appBar: AppAppBar(
            title: challenge.name,
            subtitle:
                '${challenge.challengeLength}-day challenge • ${challenge.currencyCode}',
            actions: [
              IconButton(
                tooltip: 'Switch challenge',
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: () =>
                    _openSwitcher(context, ref, challenges, challenge),
              ),
              IconButton(
                tooltip: 'Challenge details',
                icon: const Icon(Icons.open_in_new_rounded),
                onPressed: () => context.pushNamed(
                  RouteNames.challengeDetail,
                  pathParameters: {'id': '${challenge.id}'},
                ),
              ),
              const SizedBox(width: AppDimensions.space4),
            ],
          ),
          body: Stack(
            children: [
              RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(challengesListProvider);
                  ref.invalidate(challengeEntriesProvider(challenge.id));
                  await ref
                      .read(notificationSettingsProvider.notifier)
                      .reconcile();
                },
                child: isDesktop
                    ? SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          AppDimensions.space24,
                          AppDimensions.space16,
                          AppDimensions.space24,
                          bottomClearance,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppBreakpoints.wideContentMaxWidth,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 390,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: overviewChildren,
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.space24),
                                Expanded(
                                  child: AppCard(
                                    padding: const EdgeInsets.all(
                                      AppDimensions.space20,
                                    ),
                                    child: gridSection,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          0,
                          AppDimensions.space12,
                          0,
                          bottomClearance,
                        ),
                        children: [
                          AppResponsiveContainer(
                            maxWidth: 780,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ...overviewChildren,
                                const SizedBox(height: AppDimensions.space24),
                                gridSection,
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              if (pendingNumbers.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: SelectedAmountSummary(
                    selectedCount: pendingNumbers.length,
                    totalAmount: pendingTotal,
                    currencyCode: challenge.currencyCode,
                    onReview: () =>
                        _confirmPendingSelection(context, ref, challenge),
                    onClear: () =>
                        ref.read(pendingSelectionProvider.notifier).clear(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
