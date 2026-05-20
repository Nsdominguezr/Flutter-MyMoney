class CurrencyHelper {
  static String formatCOP(double monto) {
    if (monto >= 1000000) {
      return 'COP ${(monto / 1000000).toStringAsFixed(1)}M';
    } else if (monto >= 1000) {
      return 'COP ${monto.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
    }
    return 'COP ${monto.toStringAsFixed(0)}';
  }

  static String formatCOPvalue(double monto) {
    if (monto >= 1000000) {
      return '${(monto / 1000000).toStringAsFixed(1)}M';
    } else if (monto >= 1000) {
      return monto.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
    }
    return monto.toStringAsFixed(0);
  }
}