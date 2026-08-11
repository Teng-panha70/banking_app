/// Shared currency formatting helper.
///
/// Pulled out into its own file because the original project had this exact
/// logic copy-pasted into three separate screens — any future bug fix or
/// change (e.g. switching to a different currency symbol) would have meant
/// editing it in three places and hoping you didn't miss one.
class CurrencyFormatter {
  // Private constructor: this class only exposes static methods and should
  // never be instantiated.
  CurrencyFormatter._();

  /// Formats a number as currency, e.g. 12450.75 -> "$12,450.75"
  /// and -42.5 -> "-$42.50".
  static String format(double amount) {
    final bool isNegative = amount < 0;
    final double absoluteAmount = amount.abs();

    final String wholePart = absoluteAmount.truncate().toString();
    final String decimalPart = (absoluteAmount - absoluteAmount.truncate())
        .toStringAsFixed(2)
        .substring(2);

    // Insert thousands separators into the whole part.
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < wholePart.length; i++) {
      final int positionFromEnd = wholePart.length - i;
      buffer.write(wholePart[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }

    final String sign = isNegative ? '-' : '';
    return '$sign\$$buffer.$decimalPart';
  }

  /// Same as [format] but without trailing ".00" — handy for compact UI
  /// elements like quick-amount chips, e.g. 50.0 -> "$50" but 49.99 -> "$49.99".
  static String formatCompact(double amount) {
    final String full = format(amount);
    return full.endsWith('.00') ? full.substring(0, full.length - 3) : full;
  }
}