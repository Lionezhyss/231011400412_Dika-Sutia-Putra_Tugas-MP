import 'package:intl/intl.dart';

class CurrencyFormat {
  static String rupiah(double amount) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return format.format(amount);
  }
}