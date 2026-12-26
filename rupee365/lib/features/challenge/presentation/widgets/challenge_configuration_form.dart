import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/usecases/calculate_challenge_progress.dart';

/// Form payload emitted when the user submits a new challenge configuration.
class ChallengeFormData {
  const ChallengeFormData({
    required this.name,
    required this.challengeLength,
    required this.currencyCode,
    required this.reminderEnabled,
    required this.reminderTime,
  });

  final String name;
  final int challengeLength;
  final String currencyCode;
  final bool reminderEnabled;
  final TimeOfDay reminderTime;
}

/// Reusable configuration form for creating a flexible savings challenge.
class ChallengeConfigurationForm extends StatefulWidget {
  const ChallengeConfigurationForm({
    super.key,
    required this.defaultCurrencyCode,
    required this.defaultReminderEnabled,
    required this.defaultReminderTime,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final String defaultCurrencyCode;
  final bool defaultReminderEnabled;
  final TimeOfDay defaultReminderTime;
  final bool isSubmitting;
  final ValueChanged<ChallengeFormData> onSubmit;

  @override
  State<ChallengeConfigurationForm> createState() =>
      _ChallengeConfigurationFormState();
}

class _ChallengeConfigurationFormState
    extends State<ChallengeConfigurationForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _customLengthController = TextEditingController();

  int? _selectedPreset = AppConstants.defaultChallengeLength;
  bool _isCustomSelected = false;
  late String _currencyCode;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    _currencyCode = widget.defaultCurrencyCode;
    _reminderEnabled = widget.defaultReminderEnabled;
    _reminderTime = widget.defaultReminderTime;
    _customLengthController.text = AppConstants.defaultChallengeLength
        .toString();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customLengthController.dispose();
    super.dispose();
  }

  int? get _effectiveLength {
    if (_isCustomSelected) {
      return Validators.parseChallengeLength(_customLengthController.text);
    }
    return _selectedPreset;
  }

  void _selectPreset(int? preset) {
    setState(() {
      if (preset == null) {
        _isCustomSelected = true;
        _selectedPreset = null;
      } else {
        _isCustomSelected = false;
        _selectedPreset = preset;
        _customLengthController.text = preset.toString();
      }
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _handleSubmit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final length = _effectiveLength;
    if (length == null) return;

    widget.onSubmit(
      ChallengeFormData(
        name: _nameController.text.trim(),
        challengeLength: length,
        currencyCode: _currencyCode,
        reminderEnabled: _reminderEnabled,
        reminderTime: _reminderTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final length = _effectiveLength;
    final previewTarget = length != null
        ? CalculateChallengeProgress.calculateTotalTarget(length)
        : 0;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live Target Preview Card
          AppCard(
            color: AppColors.forestGreen,
            borderColor: AppColors.forestGreen,
            padding: const EdgeInsets.all(AppDimensions.space20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calculated Savings Target',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: AppDimensions.space6),
                Text(
                  length != null
                      ? CurrencyFormatter.format(
                          previewTarget,
                          currencyCode: _currencyCode,
                        )
                      : '—',
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: AppDimensions.space6),
                Text(
                  length != null
                      ? 'Numbers 1 to $length • Formula: $length × ${length + 1} ÷ 2'
                      : 'Enter a valid challenge length to preview your target.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.space24),

          // Challenge Name
          Text('Challenge Name', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppDimensions.space8),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            maxLength: 60,
            decoration: const InputDecoration(
              hintText: 'e.g. Emergency Fund, Goa Trip, 2027 Goal',
              counterText: '',
            ),
            validator: Validators.validateChallengeName,
          ),
          const SizedBox(height: AppDimensions.space20),

          // Challenge Presets
          Text('Challenge Length', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppDimensions.space4),
          Text(
            'Choose a preset or enter any custom number of entries.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppDimensions.space12),
          Wrap(
            spacing: AppDimensions.space8,
            runSpacing: AppDimensions.space8,
            children: [
              ...AppConstants.challengePresets.map((preset) {
                final selected =
                    !_isCustomSelected && _selectedPreset == preset;
                return ChoiceChip(
                  label: Text('$preset Days'),
                  selected: selected,
                  onSelected: (_) => _selectPreset(preset),
                );
              }),
              ChoiceChip(
                label: const Text('Custom'),
                selected: _isCustomSelected,
                onSelected: (_) => _selectPreset(null),
              ),
            ],
          ),
          if (_isCustomSelected) ...[
            const SizedBox(height: AppDimensions.space12),
            TextFormField(
              controller: _customLengthController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Custom Number of Entries (N)',
                hintText: 'e.g. 45, 75, 200',
              ),
              validator: Validators.validateChallengeLength,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: AppDimensions.space20),

          // Currency Selector
          Text('Currency', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppDimensions.space8),
          DropdownButtonFormField<String>(
            initialValue: _currencyCode,
            decoration: const InputDecoration(),
            items: CurrencyFormatter.supportedCurrencies.map((currency) {
              return DropdownMenuItem<String>(
                value: currency.code,
                child: Text(
                  '${currency.symbol}  ${currency.name} (${currency.code})',
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) setState(() => _currencyCode = value);
            },
          ),
          const SizedBox(height: AppDimensions.space20),

          // Reminder Preference
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space16,
              vertical: AppDimensions.space8,
            ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Daily Reminder',
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text(
                    'Get a gentle nudge if you haven\'t saved today.',
                    style: theme.textTheme.bodySmall,
                  ),
                  value: _reminderEnabled,
                  onChanged: (value) =>
                      setState(() => _reminderEnabled = value),
                ),
                if (_reminderEnabled) ...[
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.schedule_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      'Reminder Time',
                      style: theme.textTheme.titleSmall,
                    ),
                    trailing: Text(
                      DateFormatter.formatTimeOfDay(_reminderTime),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: AppColors.emeraldGreen,
                      ),
                    ),
                    onTap: _pickReminderTime,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.space16),
          Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppDimensions.space8),
              Expanded(
                child: Text(
                  'Your challenge officially starts on the date of your first saving, not today.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space24),
          AppButton(
            label: 'Create Challenge',
            icon: Icons.rocket_launch_rounded,
            isLoading: widget.isSubmitting,
            onPressed: _handleSubmit,
          ),
        ],
      ),
    );
  }
}
