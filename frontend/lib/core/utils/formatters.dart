import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat('#,##0.00', 'en_US');
final _compactFormat = NumberFormat.compact(locale: 'en_US');
final _dateFormat = DateFormat('MMM d, HH:mm');

String formatPrice(num value, {String currency = 'ETB'}) {
  return '${_currencyFormat.format(value)} $currency';
}

String formatCompact(num value) {
  return _compactFormat.format(value);
}

String formatPercent(num value) {
  final sign = value >= 0 ? '+' : '';
  return '$sign${value.toStringAsFixed(2)}%';
}

String formatDateTime(DateTime dt) {
  return _dateFormat.format(dt.toLocal());
}

String karatLabel(int karat) => '${karat}K';

String unitLabel(String unit) {
  switch (unit) {
    case 'gram':
      return 'per gram';
    case 'ounce':
      return 'per ounce';
    case 'tola':
      return 'per tola';
    case 'kilogram':
      return 'per kg';
    default:
      return unit;
  }
}
