import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/enums/number_filter.dart';
import '../../../../shared/enums/number_item_state.dart';
import 'number_grid_item.dart';

/// Responsive, filterable, searchable grid of challenge numbers 1..N.
class ChallengeNumberGrid extends StatefulWidget {
  const ChallengeNumberGrid({
    super.key,
    required this.challengeLength,
    required this.currencyCode,
    required this.savedNumbers,
    required this.pendingNumbers,
    required this.isChallengeCompleted,
    required this.filter,
    required this.onFilterChanged,
    required this.onToggleNumber,
    this.lockedNumbers = const <int>{},
    this.shrinkWrap = false,
  });

  final int challengeLength;
  final String currencyCode;
  final Set<int> savedNumbers;
  final Set<int> pendingNumbers;
  final Set<int> lockedNumbers;
  final bool isChallengeCompleted;
  final NumberFilter filter;
  final ValueChanged<NumberFilter> onFilterChanged;
  final ValueChanged<int> onToggleNumber;
  final bool shrinkWrap;

  @override
  State<ChallengeNumberGrid> createState() => _ChallengeNumberGridState();
}

class _ChallengeNumberGridState extends State<ChallengeNumberGrid> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<int> _computeFilteredNumbers() {
    final query = _searchQuery.trim();
    final result = <int>[];

    for (var n = 1; n <= widget.challengeLength; n++) {
      final isSaved = widget.savedNumbers.contains(n);
      final matchesFilter = switch (widget.filter) {
        NumberFilter.all => true,
        NumberFilter.available => !isSaved,
        NumberFilter.selected => isSaved,
      };
      if (!matchesFilter) continue;

      if (query.isNotEmpty && !n.toString().contains(query)) {
        continue;
      }
      result.add(n);
    }
    return result;
  }

  NumberItemState _stateFor(int number) {
    if (widget.savedNumbers.contains(number)) {
      return NumberItemState.saved;
    }
    if (widget.isChallengeCompleted) {
      return NumberItemState.disabled;
    }
    if (widget.pendingNumbers.contains(number)) {
      return NumberItemState.pending;
    }
    return NumberItemState.available;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final symbol = CurrencyFormatter.symbolFor(widget.currencyCode);
    final filtered = _computeFilteredNumbers();
    final showSearch = widget.challengeLength > 40;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: NumberFilter.values.map((filter) {
              final isSelected = widget.filter == filter;
              final count = switch (filter) {
                NumberFilter.all => widget.challengeLength,
                NumberFilter.available =>
                  widget.challengeLength - widget.savedNumbers.length,
                NumberFilter.selected => widget.savedNumbers.length,
              };
              return Padding(
                padding: const EdgeInsets.only(right: AppDimensions.space8),
                child: ChoiceChip(
                  label: Text('${filter.label} ($count)'),
                  selected: isSelected,
                  onSelected: (_) => widget.onFilterChanged(filter),
                ),
              );
            }).toList(),
          ),
        ),
        if (showSearch) ...[
          const SizedBox(height: AppDimensions.space12),
          TextField(
            controller: _searchController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: 'Jump to number (e.g. 50, 365)...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.space12,
                vertical: AppDimensions.space12,
              ),
              isDense: true,
            ),
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
        ],
        const SizedBox(height: AppDimensions.space12),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.space32,
            ),
            child: Center(
              child: Text(
                _searchQuery.isNotEmpty
                    ? 'No matching numbers found for "$_searchQuery".'
                    : switch (widget.filter) {
                        NumberFilter.available =>
                          'All numbers have been saved!',
                        NumberFilter.selected =>
                          'No numbers saved yet. Tap any available number to start.',
                        NumberFilter.all => 'No numbers available.',
                      },
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: widget.shrinkWrap,
            physics: widget.shrinkWrap
                ? const NeverScrollableScrollPhysics()
                : const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 68,
              mainAxisSpacing: AppDimensions.gridSpacing,
              crossAxisSpacing: AppDimensions.gridSpacing,
              childAspectRatio: 1.05,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final number = filtered[index];
              final state = _stateFor(number);
              return NumberGridItem(
                number: number,
                state: state,
                isLocked:
                    state == NumberItemState.saved &&
                    widget.lockedNumbers.contains(number),
                currencySymbol: symbol,
                onTap: () => widget.onToggleNumber(number),
              );
            },
          ),
      ],
    );
  }
}
