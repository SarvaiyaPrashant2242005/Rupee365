import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../providers/notification_providers.dart';

/// Manages daily local notification reminders and missed-day behavior.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final notifier = ref.read(notificationSettingsProvider.notifier);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Reminders',
        subtitle: 'Local offline notifications',
      ),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.space16,
                    vertical: AppDimensions.space4,
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Daily Savings Reminder',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Only reminds you if an active challenge has no saving recorded today.',
                          style: theme.textTheme.bodySmall,
                        ),
                        value: settings.enabled,
                        onChanged: (enabled) async {
                          final result = await notifier.setEnabled(enabled);
                          if (!context.mounted) return;
                          if (!result.permissionGranted && enabled) {
                            context.showAppSnackBar(
                              result.reason ??
                                  'Notification permission was denied.',
                              isError: true,
                            );
                          } else if (enabled) {
                            context.showAppSnackBar('Daily reminders enabled.');
                          } else {
                            context.showAppSnackBar('Daily reminders paused.');
                          }
                        },
                      ),
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        enabled: settings.enabled,
                        leading: Icon(
                          Icons.access_time_rounded,
                          color: settings.enabled
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        title: Text(
                          'Reminder Time',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'Default is 8:00 PM local time',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: Text(
                          DateFormatter.formatTimeOfDay(settings.timeOfDay),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: settings.enabled
                                ? AppColors.emeraldGreen
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        onTap: !settings.enabled
                            ? null
                            : () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: settings.timeOfDay,
                                );
                                if (picked != null) {
                                  await notifier.setReminderTime(picked);
                                  if (context.mounted) {
                                    context.showAppSnackBar(
                                      'Reminder time set to ${DateFormatter.formatTimeOfDay(picked)}.',
                                    );
                                  }
                                }
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space16),
                AppCard(
                  color: theme.colorScheme.secondaryContainer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: AppDimensions.space8),
                          Text(
                            'How Missed-Day Reminders Work',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.space8),
                      Text(
                        '• When you save at least one number today, today\'s reminder is skipped automatically.\n'
                        '• Reminders are consolidated into a single daily alert, even if you track multiple challenges.\n'
                        '• Delivery runs locally without internet or cloud push services.\n'
                        '• On Android devices with strict battery optimization, delivery times may vary slightly.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (settings.lastResult?.nextTriggerTime != null) ...[
                  const SizedBox(height: AppDimensions.space16),
                  AppCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          color: AppColors.emeraldGreen,
                        ),
                        const SizedBox(width: AppDimensions.space12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Next Scheduled Reminder',
                                style: theme.textTheme.labelMedium,
                              ),
                              Text(
                                '${DateFormatter.formatRelativeDay(settings.lastResult!.nextTriggerTime!)} at ${DateFormatter.formatTimeOfDay(settings.timeOfDay)}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (settings.lastResult?.reason != null) ...[
                  const SizedBox(height: AppDimensions.space16),
                  AppCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.notifications_off_outlined,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppDimensions.space12),
                        Expanded(
                          child: Text(
                            settings.lastResult!.reason!,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
