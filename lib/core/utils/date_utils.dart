import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFmt = DateFormat('MMM dd, yyyy');
  static final DateFormat _dateShortFmt = DateFormat('dd/MM/yyyy');
  static final DateFormat _apiDateFmt = DateFormat('yyyy-MM-dd');
  static final DateFormat _timeFmt = DateFormat('hh:mm a');
  static final DateFormat _dateTimeFmt = DateFormat('MMM dd, yyyy • hh:mm a');
  static final DateFormat _txTimeFmt = DateFormat('h:mm a');
  static final DateFormat _txDateFmt = DateFormat('MMM d');
  static final DateFormat _dayHeaderFmt = DateFormat('EEE, d MMM');
  static final DateFormat _longDateFmt = DateFormat('MMMM d, yyyy');
  static final DateFormat _monthYearFmt = DateFormat('MMMM yyyy');
  static final DateFormat _monthShortFmt = DateFormat('MMM');

  static String formatDate(DateTime date) => _dateFmt.format(date);

  static String formatDateShort(DateTime date) => _dateShortFmt.format(date);

  static String formatApiDate(DateTime date) => _apiDateFmt.format(date);

  static String formatTime(DateTime date) => _timeFmt.format(date);

  static String formatDateTime(DateTime date) => _dateTimeFmt.format(date);

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDate(date);
    }
  }

  /// Transaction row label: `Today · 9:05 AM`, `Yesterday · 6:30 PM`,
  /// `Jul 24 · 4:45 PM`.
  static String formatTransactionDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(day).inDays;
    final time = _txTimeFmt.format(date);
    if (diffDays == 0) return 'Today · $time';
    if (diffDays == 1) return 'Yesterday · $time';
    return '${_txDateFmt.format(date)} · $time';
  }

  /// Day group header for lists: `Today`, `Yesterday`, `Mon, 24 Jul`.
  static String formatDayHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(day).inDays;
    if (diffDays == 0) return 'Today';
    if (diffDays == 1) return 'Yesterday';
    return _dayHeaderFmt.format(date);
  }

  /// Long form date for pickers: `July 26, 2026`.
  static String formatLongDate(DateTime date) => _longDateFmt.format(date);

  /// `July 2026`.
  static String formatMonthYear(DateTime date) => _monthYearFmt.format(date);

  /// `Jul`.
  static String formatMonthShort(DateTime date) => _monthShortFmt.format(date);

  static DateTime startOfMonth(DateTime date) =>
      DateTime(date.year, date.month, 1);

  /// Exclusive end (first instant of next month).
  static DateTime startOfNextMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 1);

  static int daysInMonth(DateTime date) =>
      DateTime(date.year, date.month + 1, 0).day;

  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return DateTime.parse(dateString);
    } catch (_) {
      return null;
    }
  }

  static String formatDisplayDate(String? isoString) {
    if (isoString == null) return '—';
    final date = parseDate(isoString);
    if (date == null) return '—';
    return formatDate(date);
  }
}
