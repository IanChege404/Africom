import 'package:intl/intl.dart';

String formatCurrency(num amount, {String currencyCode = 'KES'}) {
  return NumberFormat.currency(symbol: '$currencyCode ', decimalDigits: 2)
      .format(amount);
}
