import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/enums/number_filter.dart';

class NumberFilterNotifier extends Notifier<NumberFilter> {
  @override
  NumberFilter build() => NumberFilter.all;

  void setFilter(NumberFilter filter) => state = filter;
}

final numberFilterProvider =
    NotifierProvider<NumberFilterNotifier, NumberFilter>(
      NumberFilterNotifier.new,
    );

class NumberSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query.trim();
  void clear() => state = '';
}

final numberSearchProvider = NotifierProvider<NumberSearchNotifier, String>(
  NumberSearchNotifier.new,
);
