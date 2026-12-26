import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../shared/enums/number_item_state.dart';

/// Individual animated tile in the flexible savings number grid.
class NumberGridItem extends StatelessWidget {
  const NumberGridItem({
    super.key,
    required this.number,
    required this.state,
    required this.currencySymbol,
    required this.onTap,
    this.isLocked = false,
  });

  final int number;
  final NumberItemState state;
  final String currencySymbol;
  final VoidCallback? onTap;

  /// True when a saved number is past the 18-hour undo window.
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final Color bgColor;
    final Color borderColor;
    final Color textColor;
    final bool showCheck;

    switch (state) {
      case NumberItemState.saved:
        if (isLocked) {
          bgColor = isDark ? const Color(0xFF0E4029) : const Color(0xFF137A4B);
          borderColor = bgColor;
          textColor = Colors.white.withValues(alpha: 0.72);
        } else {
          bgColor = AppColors.emeraldGreen;
          borderColor = AppColors.emeraldGreen;
          textColor = Colors.white;
        }
        showCheck = true;
      case NumberItemState.pending:
        bgColor = isDark
            ? AppColors.forestGreen.withValues(alpha: 0.9)
            : theme.colorScheme.primaryContainer;
        borderColor = AppColors.emeraldGreen;
        textColor = isDark ? AppColors.limeGreen : AppColors.forestGreen;
        showCheck = false;
      case NumberItemState.disabled:
        bgColor = theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.5,
        );
        borderColor = theme.colorScheme.outline.withValues(alpha: 0.4);
        textColor = theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);
        showCheck = false;
      case NumberItemState.available:
        bgColor = theme.colorScheme.surface;
        borderColor = theme.colorScheme.outline;
        textColor = theme.colorScheme.onSurface;
        showCheck = false;
    }

    // Saved tiles remain tappable so users can undo within 18h (or see lock message).
    final isInteractive =
        state == NumberItemState.available ||
        state == NumberItemState.pending ||
        state == NumberItemState.saved;

    return Semantics(
      button: isInteractive,
      selected: state == NumberItemState.pending,
      label: switch (state) {
        NumberItemState.saved =>
          isLocked
              ? '$currencySymbol$number saved and locked'
              : '$currencySymbol$number saved, tap to undo',
        NumberItemState.pending => '$currencySymbol$number selected',
        NumberItemState.disabled => '$currencySymbol$number unavailable',
        NumberItemState.available => '$currencySymbol$number available',
      },
      child: AnimatedScale(
        scale: state == NumberItemState.pending ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            border: Border.all(
              color: borderColor,
              width: state == NumberItemState.pending ? 2 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            child: InkWell(
              onTap: isInteractive ? onTap : null,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$number',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: textColor,
                          fontWeight: state == NumberItemState.available
                              ? FontWeight.w600
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  if (showCheck)
                    Positioned(
                      top: 3,
                      right: 3,
                      child: Icon(
                        isLocked
                            ? Icons.lock_outline_rounded
                            : Icons.check_circle_rounded,
                        size: 12,
                        color: isLocked
                            ? Colors.white.withValues(alpha: 0.72)
                            : Colors.white,
                      ),
                    ),
                  if (state == NumberItemState.pending)
                    Positioned(
                      top: 3,
                      right: 3,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.emeraldGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
