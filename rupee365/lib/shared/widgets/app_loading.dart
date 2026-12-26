import 'package:flutter/material.dart';

import '../../app/theme/app_dimensions.dart';

/// Centered loading indicator with optional caption.
class AppLoading extends StatelessWidget {
  const AppLoading({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(
            strokeWidth: 2.8,
            color: theme.colorScheme.primary,
          ),
          if (message != null) ...[
            const SizedBox(height: AppDimensions.space16),
            Text(message!, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
