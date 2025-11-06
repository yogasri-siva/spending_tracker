import 'package:intl/intl.dart';

/// Format a double as Indian Rupee currency (e.g. ₹12,345.67).
String formatCurrency(double amount) {
  final format = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  return format.format(amount);
}

/// Format a [DateTime] as a readable string (e.g. 06 Nov 2025).
String formatDate(DateTime date) {
  final formatter = DateFormat('dd MMM yyyy');
  return formatter.format(date);
}