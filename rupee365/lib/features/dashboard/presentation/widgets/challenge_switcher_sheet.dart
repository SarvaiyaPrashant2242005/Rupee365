import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../challenge/domain/entities/challenge_entity.dart';

/// Bottom sheet allowing the user to switch quickly between challenges.
class ChallengeSwitcherSheet extends StatelessWidget {
  const ChallengeSwitcherSheet({
    super.key,
    required this.challenges,
    required this.selectedChallengeId,
    required this.onSelect,
    required this.onCreateNew,
  });

  final List<ChallengeEntity> challenges;
  final int? selectedChallengeId;
  final ValueChanged<ChallengeEntity> onSelect;
  final VoidCallback onCreateNew;

  static Future<void> show({
    required BuildContext context,
    required List<ChallengeEntity> challenges,
    required int? selectedChallengeId,
    required ValueChanged<ChallengeEntity> onSelect,
    required VoidCallback onCreateNew,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChallengeSwitcherSheet(
        challenges: challenges,
        selectedChallengeId: selectedChallengeId,
        onSelect: onSelect,
        onCreateNew: onCreateNew,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.space20,
        0,
        AppDimensions.space20,
        AppDimensions.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Challenges', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppDimensions.space4),
          Text(
            'Switch between active and completed challenges.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppDimensions.space16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: challenges.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppDimensions.space8),
              itemBuilder: (context, index) {
                final challenge = challenges[index];
                final isSelected = challenge.id == selectedChallengeId;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.radiusMedium,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.emeraldGreen
                          : theme.colorScheme.outline,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  tileColor: isSelected
                      ? theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.45,
                        )
                      : null,
                  title: Text(
                    challenge.name,
                    style: theme.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${challenge.challengeLength} days • Target ${CurrencyFormatter.format(challenge.targetAmount, currencyCode: challenge.currencyCode)} • ${challenge.status.label}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.emeraldGreen,
                        )
                      : const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelect(challenge);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: AppDimensions.space16),
          AppButton(
            label: 'Create New Challenge',
            icon: Icons.add_rounded,
            onPressed: () {
              Navigator.of(context).pop();
              onCreateNew();
            },
          ),
        ],
      ),
    );
  }
}
