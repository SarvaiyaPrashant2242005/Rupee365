import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_responsive_container.dart';

/// Sticky/floating bottom bar summarizing the currently staged multi-number selection.
class SelectedAmountSummary extends StatelessWidget {
  const SelectedAmountSummary({
    super.key,
    required this.selectedCount,
    required this.totalAmount,
    required this.currencyCode,
    required this.onReview,
    required this.onClear,
  });

  final int selectedCount;
  final int totalAmount;
  final String currencyCode;
  final VoidCallback onReview;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final formattedTotal = CurrencyFormatter.format(
      totalAmount,
      currencyCode: currencyCode,
    );

    final barContent = Material(
      color: AppColors.forestGreen,
      elevation: 10,
      borderRadius: isWide
          ? BorderRadius.circular(AppDimensions.radiusXLarge)
          : BorderRadius.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.space20,
          vertical: AppDimensions.space12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$selectedCount ${selectedCount == 1 ? 'number' : 'numbers'} selected',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedTotal,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onClear,
              tooltip: 'Clear selection',
              icon: Icon(
                Icons.close_rounded,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            const SizedBox(width: AppDimensions.space8),
            AppButton(
              label: 'Confirm',
              icon: Icons.check_rounded,
              expand: false,
              onPressed: onReview,
            ),
          ],
        ),
      ),
    );

    if (isWide) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.space24,
            0,
            AppDimensions.space24,
            AppDimensions.space16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: barContent,
            ),
          ),
        ),
      );
    }

    return SafeArea(top: false, child: barContent);
  }
}
