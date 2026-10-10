import 'package:flutter/material.dart';

enum FinancePeriod { weekly, monthly, yearly, custom }

extension FinancePeriodRange on FinancePeriod {
  /// The [start, end] date bounds for this period, evaluated against
  /// "now" and shifted by [offset] whole periods (e.g. -1 = last
  /// month for [FinancePeriod.monthly]). [offset] is ignored for
  /// [FinancePeriod.custom]. At [offset] 0 (the current period),
  /// [end] is "now" (a to-date range); for past periods, [end] is
  /// that period's actual last day, since "now" doesn't apply to a
  /// fully-elapsed period. [customRange] is required (and used) only
  /// for [FinancePeriod.custom] — falls back to the current calendar
  /// month when a custom period has no range picked yet.
  (DateTime, DateTime) range({DateTimeRange? customRange, int offset = 0}) {
    final now = DateTime.now();
    switch (this) {
      case FinancePeriod.weekly:
        final currentWeekStart = now.subtract(Duration(days: now.weekday - 1));
        final start = DateTime(
          currentWeekStart.year,
          currentWeekStart.month,
          currentWeekStart.day,
        ).add(Duration(days: 7 * offset));
        final end = offset == 0 ? now : start.add(const Duration(days: 6));
        return (start, _endOfDay(end));
      case FinancePeriod.monthly:
        final start = DateTime(now.year, now.month + offset, 1);
        final end = offset == 0 ? now : DateTime(start.year, start.month + 1, 0);
        return (start, _endOfDay(end));
      case FinancePeriod.yearly:
        final start = DateTime(now.year + offset, 1, 1);
        final end = offset == 0 ? now : DateTime(start.year, 12, 31);
        return (start, _endOfDay(end));
      case FinancePeriod.custom:
        if (customRange == null) {
          return (DateTime(now.year, now.month, 1), _endOfDay(now));
        }
        return (customRange.start, _endOfDay(customRange.end));
    }
  }

  /// Short phrase for banner/summary copy, e.g. "this week".
  String get label {
    switch (this) {
      case FinancePeriod.weekly:
        return 'this week';
      case FinancePeriod.monthly:
        return 'this month';
      case FinancePeriod.yearly:
        return 'this year';
      case FinancePeriod.custom:
        return 'in this range';
    }
  }
}

DateTime _endOfDay(DateTime date) =>
    DateTime(date.year, date.month, date.day, 23, 59, 59);
