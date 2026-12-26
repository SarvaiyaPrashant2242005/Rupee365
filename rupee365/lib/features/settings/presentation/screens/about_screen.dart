import 'package:flutter/material.dart';

import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../../../shared/widgets/rupee365_logo.dart';

/// Displays app overview, offline privacy commitment, and disclaimer.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: const AppAppBar(title: 'About ${AppConstants.appName}'),
      body: ListView(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.screenPadding,
        ),
        children: [
          AppResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppDimensions.space24),
                  child: Column(
                    children: [
                      const Rupee365Logo(size: 72),
                      const SizedBox(height: AppDimensions.space16),
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppDimensions.space4),
                      Text(
                        AppConstants.tagline,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppDimensions.space8),
                      Text(
                        'Version ${AppConstants.appVersion}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How It Works', style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppDimensions.space8),
                      Text(
                        'Rupee365 helps you build a consistent saving habit using flexible number challenges. Create any goal from 1 to 3,650 numbers, select amounts in any order, log multiple entries on the same day, and watch your progress add up automatically.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Privacy Policy',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppDimensions.space8),
                      Text(
                        '• Completely offline: Rupee365 does not require login or internet access.\n'
                        '• Local storage only: All challenges, savings logs, and settings are stored strictly inside your device\'s local SQLite database and preferences.\n'
                        '• No analytics or tracking: We do not collect, transmit, or sell personal or financial data.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space16),
                AppCard(
                  color: theme.colorScheme.secondaryContainer,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: AppDimensions.space12),
                      Expanded(
                        child: Text(
                          'Important: Rupee365 is strictly a personal savings tracker. It does not connect to bank accounts, transfer, hold, or invest actual money.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
