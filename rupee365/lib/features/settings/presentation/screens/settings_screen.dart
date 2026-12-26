import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_responsive_container.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/settings_providers.dart';

/// Application settings screen for theme, reminders, currency, and app info.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    final notifSettings = ref.watch(notificationSettingsProvider);
    final currencyInfo = CurrencyFormatter.infoFor(defaultCurrency);

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Settings',
        subtitle: 'Customize Rupee365',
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
                Text('Appearance', style: theme.textTheme.labelMedium),
                const SizedBox(height: AppDimensions.space8),
                AppCard(
                  padding: const EdgeInsets.all(AppDimensions.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme', style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppDimensions.space12),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('System'),
                              icon: Icon(
                                Icons.brightness_auto_rounded,
                                size: 18,
                              ),
                            ),
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode_rounded, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode_rounded, size: 18),
                            ),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (selection) {
                            ref
                                .read(themeModeProvider.notifier)
                                .setThemeMode(selection.first);
                          },
                        ),
                      ),
                      const SizedBox(height: AppDimensions.space6),
                      Text(
                        'Currently using ${_themeLabel(themeMode)} mode.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space20),

                Text('Preferences', style: theme.textTheme.labelMedium),
                const SizedBox(height: AppDimensions.space8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: Text(
                          'Daily Reminders',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          notifSettings.enabled
                              ? 'On • ${DateFormatter.formatTimeOfDay(notifSettings.timeOfDay)}'
                              : 'Off',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            context.pushNamed(RouteNames.notificationSettings),
                      ),
                      const Divider(indent: 56),
                      ListTile(
                        leading: const Icon(Icons.currency_rupee_rounded),
                        title: Text(
                          'Default Currency',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          '${currencyInfo.symbol} ${currencyInfo.name} (${currencyInfo.code})',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () =>
                            _showCurrencyPicker(context, ref, defaultCurrency),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.space20),

                Text('Information', style: theme.textTheme.labelMedium),
                const SizedBox(height: AppDimensions.space8),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: Text(
                          'About ${AppConstants.appName}',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          AppConstants.tagline,
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.pushNamed(RouteNames.about),
                      ),
                      const Divider(indent: 56),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: Text(
                          'Privacy & Offline Storage',
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Text(
                          'All data stays on this device. No tracking.',
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.pushNamed(RouteNames.about),
                      ),
                      const Divider(indent: 56),
                      ListTile(
                        leading: const Icon(Icons.verified_outlined),
                        title: Text(
                          'App Version',
                          style: theme.textTheme.titleSmall,
                        ),
                        trailing: Text(
                          AppConstants.appVersion,
                          style: theme.textTheme.bodyMedium,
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

  Future<void> _showCurrencyPicker(
    BuildContext context,
    WidgetRef ref,
    String currentCode,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) {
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
              Text(
                'Default Currency',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppDimensions.space4),
              Text(
                'Used as the default when creating new challenges.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppDimensions.space12),
              ...CurrencyFormatter.supportedCurrencies.map((currency) {
                final selected = currency.code == currentCode;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(child: Text(currency.symbol)),
                  title: Text(currency.name),
                  subtitle: Text(currency.code),
                  trailing: selected ? const Icon(Icons.check_rounded) : null,
                  onTap: () {
                    ref
                        .read(defaultCurrencyProvider.notifier)
                        .setCurrency(currency.code);
                    Navigator.of(context).pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
