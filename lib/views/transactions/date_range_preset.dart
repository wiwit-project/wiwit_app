import 'package:material_ui/material_ui.dart' show DateTimeRange;

/// Rolling date ranges for the transaction date filter. Each range ends today
/// and includes today, so it is recomputed whenever the list reloads.
enum DateRangePreset {
  today('Today'),
  yesterday('Yesterday'),
  last7Days('Last 7 days'),
  last30Days('Last 30 days'),
  last90Days('Last 90 days'),
  lastYear('Last 1 year');

  const DateRangePreset(this.label);
  final String label;

  /// Uses calendar dates at midnight, matching [showDateRangePicker] results.
  DateTimeRange range(DateTime now) {
    final todayDate = DateTime(now.year, now.month, now.day);
    DateTimeRange endingToday(DateTime start) =>
        DateTimeRange(start: start, end: todayDate);
    DateTime daysAgo(int days) =>
        DateTime(todayDate.year, todayDate.month, todayDate.day - days);

    return switch (this) {
      today => DateTimeRange(start: todayDate, end: todayDate),
      yesterday => DateTimeRange(start: daysAgo(1), end: daysAgo(1)),
      last7Days => endingToday(daysAgo(6)),
      last30Days => endingToday(daysAgo(29)),
      last90Days => endingToday(daysAgo(89)),
      lastYear => endingToday(_dayAfterOneYearBefore(todayDate)),
    };
  }

  /// 29 Feb clamps to 28 Feb a year earlier, so the range starts on 1 Mar.
  static DateTime _dayAfterOneYearBefore(DateTime date) {
    final year = date.year - 1;
    final lastDayOfMonth = DateTime(year, date.month + 1, 0).day;
    final day = date.day < lastDayOfMonth ? date.day : lastDayOfMonth;
    return DateTime(year, date.month, day + 1);
  }
}
