import 'package:intl/intl.dart';

class Helpers {
  static String currencySymbol = '₹';
  static double conversionRate = 1.0;

  static String formatCurrency(double amount) {
    final converted = amount * conversionRate;
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: currencySymbol, decimalDigits: 0);
    return formatter.format(converted);
  }

  static String formatCurrencyShort(double amount) {
    final converted = amount * conversionRate;
    if (converted >= 100000) {
      return '$currencySymbol${(converted / 100000).toStringAsFixed(1)}L';
    } else if (converted >= 1000) {
      return '$currencySymbol${(converted / 1000).toStringAsFixed(1)}K';
    }
    return '$currencySymbol${converted.toStringAsFixed(0)}';
  }

  static String formatDate(DateTime date) {
    return DateFormat('MMM d').format(date);
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.month == end.month) {
      return '${DateFormat('MMM d').format(start)} – ${DateFormat('d, y').format(end)}';
    }
    return '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d, y').format(end)}';
  }

  static String formatFullDate(DateTime date) {
    return DateFormat('MMMM d, yyyy').format(date);
  }

  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(dateTime);
  }

  static double calculateSettlementPercentage(double totalPaid, double totalOwed) {
    if (totalOwed == 0) return 100;
    return ((totalPaid / totalOwed) * 100).clamp(0, 100);
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}
