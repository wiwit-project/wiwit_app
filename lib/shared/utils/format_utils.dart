import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final _amountFormat = NumberFormat('#,##0.00', 'en_US');
final _dateFormat = DateFormat('dd/MM/yyyy', 'en_US');
final _longDateFormat = DateFormat('EEE, d MMM yyyy', 'en_US');
final _timeFormat = DateFormat('HH:mm', 'en_US');
final _monthKeyFormat = DateFormat('y-MM', 'en_US');
final _monthYearFormat = DateFormat('MMMM yyyy', 'en_US');

/// Formats whole cents the way the amount field shows them, e.g. `1,234.50`.
String formatAmount(int cents) => _amountFormat.format(cents / 100);

enum CurrencyDisplay {
  /// Show currency by the symbol. Eg: `RM`
  symbol,

  /// Show currency by the standard code. Eg : `MYR`
  code,
}

/// Determine if currency better displayed with space or without
final _needsCurrencySpace = RegExp(r'[^\p{S}\p{Z}]$', unicode: true);

/// The display symbol.
String currencySymbol(String? isoCode, [CurrencyDisplay display = .symbol]) {
  if (isoCode == null) return '';
  if (display == .code) return isoCode.toUpperCase();
  return NumberFormat.simpleCurrency(
    locale: 'en_US',
    name: isoCode.toUpperCase(),
  ).currencySymbol;
}

/// Follows the CLDR rule:
/// a non-breaking space unless the symbol ends in a sign such as `$` or `€`,
/// Example: `RM 3.00`, `Afl. 3.00`, `MYR 3.00`, and `$3.00`.
String currencyPrefix(String? isoCode, [CurrencyDisplay display = .symbol]) {
  final symbol = currencySymbol(isoCode, display);
  return _needsCurrencySpace.hasMatch(symbol) ? '$symbol ' : symbol;
}

/// Reads an amount the API sent us, e.g. `3.5`, as whole cents.
int parseAmountInCents(String amount) {
  final value = double.tryParse(amount) ?? 0;

  return (value * 100).round();
}

/// Format date to dd/MM/yyyy
String formatDate(DateTime date) => _dateFormat.format(date);

/// Formats the time of day on a 24 hour clock, e.g. `14:32`.
String formatTime(DateTime date) => _timeFormat.format(date);

/// Formats a date followed by its time, e.g. `03/10/2026 14:32`.
///
/// Today and yesterday are named instead, e.g. `Today 14:32`.
String formatDateTime(DateTime date) =>
    '${formatRelativeDate(date)} ${formatTime(date)}';

/// Formats a date as the `y-MM` month key the analytics API expects, e.g.
/// `2026-09`.
String formatMonthKey(DateTime date) => _monthKeyFormat.format(date);

/// Formats a month heading, e.g. `October 2026`.
String formatMonthYear(DateTime date) => _monthYearFormat.format(date);

/// The full date the way the detail sheet spells it out, e.g. `Wed, 29 Jul
/// 2026`.
String formatLongDate(DateTime date) => _longDateFormat.format(date);

/// Format relative day
String formatRelativeDate(DateTime date) {
  final today = DateUtils.dateOnly(DateTime.now());
  final day = DateUtils.dateOnly(date);

  if (day == today) return 'Today';
  if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';

  return formatDate(day);
}
