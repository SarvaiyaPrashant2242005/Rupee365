import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/app_button.dart';

/// Modal bottom sheet allowing users to review, deselect, pick date, and
/// confirm saving multiple selected numbers in a single transaction.
class NumberSelectionSheet extends StatefulWidget {
  const NumberSelectionSheet({
    super.key,
    required this.initialNumbers,
    required this.currencyCode,
    required this.isFirstSaving,
    required this.onConfirm,
  });

  final List<int> initialNumbers;
  final String currencyCode;
  final bool isFirstSaving;
  final Future<void> Function(List<int> numbers, DateTime savedDate) onConfirm;

  static Future<void> show({
    required BuildContext context,
    required List<int> selectedNumbers,
    required String currencyCode,
    required bool isFirstSaving,
    required Future<void> Function(List<int> numbers, DateTime savedDate)
    onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => NumberSelectionSheet(
        initialNumbers: selectedNumbers,
        currencyCode: currencyCode,
        isFirstSaving: isFirstSaving,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<NumberSelectionSheet> createState() => _NumberSelectionSheetState();
}

class _NumberSelectionSheetState extends State<NumberSelectionSheet> {
  late List<int> _numbers;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _numbers = List<int>.from(widget.initialNumbers)..sort();
  }

  int get _totalAmount => _numbers.fold<int>(0, (sum, n) => sum + n);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _handleConfirm() async {
    if (_numbers.isEmpty || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await widget.onConfirm(_numbers, _selectedDate);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symbol = CurrencyFormatter.symbolFor(widget.currencyCode);
    final formattedTotal = CurrencyFormatter.format(
      _totalAmount,
      currencyCode: widget.currencyCode,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.space20,
        0,
        AppDimensions.space20,
        AppDimensions.space24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confirm Savings',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_numbers.length} ${_numbers.length == 1 ? 'entry' : 'entries'} • Tap any chip to remove',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                formattedTotal,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.emeraldGreen,
                ),
              ),
            ],
          ),
          if (widget.isFirstSaving) ...[
            const SizedBox(height: AppDimensions.space12),
            Container(
              padding: const EdgeInsets.all(AppDimensions.space12),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.flag_rounded,
                    size: 18,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: AppDimensions.space8),
                  Expanded(
                    child: Text(
                      'This first saving will officially set your challenge start date to ${DateFormatter.formatMedium(_selectedDate)}.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.space16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 180),
            child: SingleChildScrollView(
              child: _numbers.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.space16,
                      ),
                      child: Text(
                        'No numbers remaining. Close this sheet to select numbers.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    )
                  : Wrap(
                      spacing: AppDimensions.space8,
                      runSpacing: AppDimensions.space8,
                      children: _numbers.map((number) {
                        return InputChip(
                          label: Text('$symbol$number'),
                          onDeleted: _isSaving
                              ? null
                              : () => setState(() => _numbers.remove(number)),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: AppDimensions.space16),
          const Divider(),
          const SizedBox(height: AppDimensions.space12),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppDimensions.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saving Date', style: theme.textTheme.labelMedium),
                    Text(
                      DateFormatter.formatRelativeDay(_selectedDate),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _isSaving ? null : _pickDate,
                child: const Text('Change'),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.space20),
          AppButton(
            label: _numbers.isEmpty
                ? 'Select a Number'
                : 'Save $formattedTotal',
            icon: Icons.check_circle_outline_rounded,
            isLoading: _isSaving,
            onPressed: _numbers.isEmpty ? null : _handleConfirm,
          ),
        ],
      ),
    );
  }
}
