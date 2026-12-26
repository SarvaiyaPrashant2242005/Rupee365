import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../../savings/presentation/providers/savings_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/challenge_providers.dart';
import '../widgets/challenge_configuration_form.dart';

/// Screen for configuring and creating a new flexible savings challenge.
class CreateChallengeScreen extends ConsumerStatefulWidget {
  const CreateChallengeScreen({super.key});

  @override
  ConsumerState<CreateChallengeScreen> createState() =>
      _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends ConsumerState<CreateChallengeScreen> {
  bool _isSubmitting = false;

  Future<void> _handleCreate(ChallengeFormData formData) async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      final created = await ref
          .read(createChallengeUseCaseProvider)
          .call(
            name: formData.name,
            challengeLength: formData.challengeLength,
            currencyCode: formData.currencyCode,
            reminderEnabled: formData.reminderEnabled,
            reminderHour: formData.reminderTime.hour,
            reminderMinute: formData.reminderTime.minute,
          );

      // Make the newly created challenge the active dashboard challenge.
      ref.read(pendingSelectionProvider.notifier).clear();
      await ref
          .read(activeChallengeIdProvider.notifier)
          .setActiveChallenge(created.id);

      // Request notification permission only if user kept reminder enabled.
      if (formData.reminderEnabled) {
        final notifState = ref.read(notificationSettingsProvider);
        if (notifState.enabled) {
          await ref.read(notificationSettingsProvider.notifier).reconcile();
        }
      }

      if (!mounted) return;
      context.showAppSnackBar(
        'Created "${created.name}" (${created.challengeLength} days).',
      );
      context.goNamed(RouteNames.dashboard);
    } on AppException catch (e) {
      if (mounted) {
        context.showAppSnackBar(e.message, isError: true);
      }
    } catch (_) {
      if (mounted) {
        context.showAppSnackBar(
          'Unable to create challenge. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultCurrency = ref.watch(defaultCurrencyProvider);
    final notifSettings = ref.watch(notificationSettingsProvider);

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Create Challenge',
        subtitle: 'Configure your savings goal',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.screenPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.maxContentWidth,
              ),
              child: ChallengeConfigurationForm(
                defaultCurrencyCode: defaultCurrency,
                defaultReminderEnabled: notifSettings.enabled,
                defaultReminderTime: notifSettings.timeOfDay,
                isSubmitting: _isSubmitting,
                onSubmit: _handleCreate,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
