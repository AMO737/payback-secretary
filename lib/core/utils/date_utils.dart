import 'package:intl/intl.dart';

class DateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('yyyy/MM/dd').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('yyyy/MM/dd HH:mm').format(date);
  }

  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);

    if (difference.inDays == 0) {
      return '今日';
    } else if (difference.inDays == 1) {
      return '明日';
    } else if (difference.inDays == -1) {
      return '昨日';
    } else if (difference.inDays.abs() < 7) {
      return '${difference.inDays.abs()}日前';
    } else {
      return formatDate(date);
    }
  }
}
