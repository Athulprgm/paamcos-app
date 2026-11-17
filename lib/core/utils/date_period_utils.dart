import 'package:intl/intl.dart';

/// Period (`YYYY-MM`) + follow-up date helpers.
class DatePeriodUtils {
  DatePeriodUtils._();

  static final DateFormat _periodLabel = DateFormat('MMM yyyy');
  static final DateFormat _dayLabel = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeLabel = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _noteStamp = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _timeOnly = DateFormat('hh:mm a');

  // ── Period (YYYY-MM) ────────────────────────────────────────────────────

  static String periodOf(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';

  static String currentPeriod() => periodOf(DateTime.now());

  /// Most recent [count] periods descending (current month first).
  static List<String> recentPeriods({int count = 12, DateTime? from}) {
    final DateTime anchor = from ?? DateTime.now();
    final List<String> periods = <String>[];
    DateTime cursor = DateTime(anchor.year, anchor.month);
    for (int i = 0; i < count; i++) {
      periods.add(periodOf(cursor));
      cursor = DateTime(cursor.year, cursor.month - 1);
    }
    return periods;
  }

  /// `2026-11` -> `Nov 2026`
  static String labelOfPeriod(String period) {
    final DateTime? parsed = parsePeriod(period);
    if (parsed == null) return period;
    return _periodLabel.format(parsed);
  }

  static DateTime? parsePeriod(String period) {
    final List<String> parts = period.split('-');
    if (parts.length != 2) return null;
    final int? year = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) return null;
    return DateTime(year, month);
  }

  // ── Date-only helpers ───────────────────────────────────────────────────

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime get today => dateOnly(DateTime.now());

  static bool isSameDay(DateTime? a, DateTime? b) =>
      a != null && b != null && dateOnly(a) == dateOnly(b);

  static bool isToday(DateTime? d) => d != null && dateOnly(d) == today;

  /// Follow-up date strictly before today.
  static bool isOverdue(DateTime? d) =>
      d != null && dateOnly(d).isBefore(today);

  /// Follow-up date strictly after today.
  static bool isUpcoming(DateTime? d) =>
      d != null && dateOnly(d).isAfter(today);

  static bool isDueToday(DateTime? d) => isToday(d);

  /// `today` | `upcoming` | `overdue` | `none`
  static String followUpBucket(DateTime? d) {
    if (d == null) return 'none';
    if (isOverdue(d)) return 'overdue';
    if (isToday(d)) return 'today';
    return 'upcoming';
  }

  // ── Display formatting ──────────────────────────────────────────────────

  static String formatDate(DateTime d) => _dayLabel.format(d);

  static String formatDateTime(DateTime d) => _dateTimeLabel.format(d);

  static String formatTime(DateTime d) => _timeOnly.format(d);

  /// Note history stamp: `2026-11-12 14:05`
  static String noteStamp(DateTime d) => _noteStamp.format(d);

  /// Compact relative label: `Today`, `Yesterday`, `12 Nov`.
  static String relativeLabel(DateTime d) {
    final DateTime only = dateOnly(d);
    if (only == today) return 'Today';
    if (only == today.subtract(const Duration(days: 1))) return 'Yesterday';
    if (only == today.add(const Duration(days: 1))) return 'Tomorrow';
    return DateFormat('dd MMM').format(only);
  }

  /// Follow-up pill label: `Overdue • 10 Nov`, `Due Today`, `15 Nov`.
  static String followUpLabel(DateTime d) {
    if (isOverdue(d)) return 'Overdue • ${DateFormat('dd MMM').format(d)}';
    if (isToday(d)) return 'Due Today';
    return DateFormat('dd MMM yyyy').format(d);
  }

  /// `2026-11-12` string for API payloads.
  static String apiDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
