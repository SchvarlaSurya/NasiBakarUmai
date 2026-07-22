import 'package:intl/intl.dart';

final NumberFormat _rupiahFormat = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// Formats [amount] as Rupiah, e.g. `15000` becomes `Rp 15.000`.
String formatRupiah(int amount) => _rupiahFormat.format(amount);
