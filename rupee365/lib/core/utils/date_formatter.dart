import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Consistent date and time formatting helpers using `intl`.
abstract final class DateFormatter {
  static final DateFormat _mediumDate = DateFormat('d MMM yyyy');
  static final DateFormat _longDate = DateFormat('MMMM d, yyyy');
  static final DateFormat _shortDate = DateFormat('d MMM');
  static final DateFormat _time12h = DateFormat('h:mm a');

  static String formatMedium(DateTime date) =>
      _mediumDate.format(date.toLocal());

  static String formatLong(DateTime date) => _longDate.format(date.toLocal());

  static String formatShort(DateTime date) => _shortDate.format(date.toLocal());

  static String formatRelativeDay(DateTime date, {DateTime? now}) {
    final reference = (now ?? DateTime.now()).toLocal();
    final target = date.toLocal();
    final refDay = DateTime(reference.year, reference.month, reference.day);
    final targetDay = DateTime(target.year, target.month, target.day);
    final diff = refDay.difference(targetDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return formatLong(target);
  }

  static String formatTimeOfDay(TimeOfDay time) {
    final dt = DateTime(2000, 1, 1, time.hour, time.minute);
    return _time12h.format(dt);
  }

  static String formatHourMinute(int hour, int minute) {
    final dt = DateTime(2000, 1, 1, hour, minute);
    return _time12h.format(dt);
  }

  /// Human-readable inclusive duration label between [start] and [end].
  static String formatDurationDays(DateTime start, DateTime end) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day);
    final days = endDay.difference(startDay).inDays.abs() + 1;
    return days == 1 ? '1 day' : '$days days';
  }
}
