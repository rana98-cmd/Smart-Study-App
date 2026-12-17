import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_constants.dart';

/// Date and time helpers (no extra package needed).
class AppDateUtils {
  AppDateUtils._();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Firestore Timestamp -> DateTime.
  /// A brand-new document can still have a pending server time (null),
  /// so we fall back to "now" instead of crashing.
  static DateTime fromFirestore(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.now();
  }

  /// 5 Dec 2026
  static String date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// 2:05 PM
  static String time(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  /// 5 Dec 2026, 2:05 PM
  static String dateTime(DateTime d) => '${date(d)}, ${time(d)}';

  /// "14:05" -> "2:05 PM"
  static String hhmmTo12h(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return hhmm;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return time(DateTime(2000, 1, 1, h, m));
  }

  /// 9 and 5 -> "09:05"
  static String toHhmm(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 1 -> "Monday"
  static String dayName(int weekday) => AppConstants.weekDays[(weekday - 1) % 7];

  /// 1 -> "Mon"
  static String shortDay(int weekday) => dayName(weekday).substring(0, 3);

  /// Whole days from today to [d] (0 = today, negative = past).
  static int daysLeft(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    return target.difference(today).inDays;
  }

  /// "Overdue", "Due in 45 min", "Due in 5 h", "Due tomorrow", "Due in 3 days"
  static String dueText(DateTime due) {
    final diff = due.difference(DateTime.now());
    if (diff.isNegative) return 'Overdue';
    if (diff.inMinutes < 60) return 'Due in ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Due in ${diff.inHours} h';
    final days = daysLeft(due);
    if (days == 1) return 'Due tomorrow';
    return 'Due in $days days';
  }

  /// "Today", "Tomorrow", "In 12 days", "Done"
  static String examCountdown(DateTime examDate) {
    final days = daysLeft(examDate);
    if (days < 0) return 'Done';
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }

  /// "just now", "5 min ago", "3 h ago", "2 days ago", or the date
  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return diff.inDays == 1 ? '1 day ago' : '${diff.inDays} days ago';
    return date(d);
  }
}
