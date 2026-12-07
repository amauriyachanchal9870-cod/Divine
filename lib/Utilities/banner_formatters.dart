import 'package:intl/intl.dart';

class BannerFormatters {
  BannerFormatters._();

  static final NumberFormat _inrFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatRupees(double amount) {
    if (amount % 1 == 0) {
      return _inrFormatter.format(amount.toInt());
    }
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatDayMonthYear(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDayMonth(DateTime date) {
    return DateFormat('dd MMM').format(date);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${formatDayMonth(start)} - ${formatDayMonthYear(end)}';
    }
    return '${formatDayMonthYear(start)} - ${formatDayMonthYear(end)}';
  }
}

