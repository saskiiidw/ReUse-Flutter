import 'package:intl/intl.dart';

/// Padanan formatRupiah di komponen Kotlin (§3.10).
/// Contoh output: `Rp 1.250.000`.
String formatRupiah(int price) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(price);
}
