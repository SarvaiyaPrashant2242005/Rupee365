extension DateTimeX on DateTime {
  /// Returns a local calendar date stripped of hour/minute/second/microsecond.
  DateTime get dateOnly {
    final local = toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// Whether this timestamp falls on the same local calendar date as [other].
  bool isSameLocalDay(DateTime other) {
    final a = toLocal();
    final b = other.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Whether this timestamp falls on today's local calendar date.
  bool get isToday => isSameLocalDay(DateTime.now());
}
