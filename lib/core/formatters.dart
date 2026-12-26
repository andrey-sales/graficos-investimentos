import 'package:intl/intl.dart';

abstract final class Formatters {
  static final _decimal = NumberFormat('#,##0.00', 'pt_BR');
  static final _axis = NumberFormat('0.##', 'pt_BR');
  static final _date = DateFormat('dd/MM/yyyy');
  static final _shortDate = DateFormat('dd/MM');

  static const _symbols = {'BRL': r'R$', 'USD': r'US$', 'EUR': '€'};

  static String price(double value, String currency) =>
      '${_symbols[currency] ?? currency} ${_decimal.format(value)}';

  static String percent(double value) {
    final text = _decimal.format(value.abs());
    if (text == '0,00') return '$text%';
    return '${value > 0 ? '+' : '-'}$text%';
  }

  static String axisPercent(double value) => '${_axis.format(value)}%';

  static String date(DateTime value) => _date.format(value);

  static String shortDate(DateTime value) => _shortDate.format(value);
}
