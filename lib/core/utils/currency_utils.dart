import 'package:intl/intl.dart';

class CurrencyUtils {
  static String formatYen(int amount) {
    final formatter = NumberFormat('#,###');
    return '¥${formatter.format(amount)}';
  }

  static String formatYenWithSign(int amount) {
    final formatted = formatYen(amount.abs());
    return amount >= 0 ? '+$formatted' : '-$formatted';
  }
}
