import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
final _dateFormat = DateFormat('dd/MM/yyyy');
final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');

String formatSoles(double amount) => _currencyFormat.format(amount);

String formatDate(DateTime date) => _dateFormat.format(date);

String formatDateTime(DateTime date) => _dateTimeFormat.format(date);

String maskAccountNumber(String numero) {
  if (numero.length <= 8) return numero;
  return '••••-••••-${numero.substring(numero.length - 4)}';
}

String generateAccountNumber() {
  final now = DateTime.now().millisecondsSinceEpoch;
  final suffix = (now % 10000000000).toString().padLeft(10, '0');
  return '0011-0242-01$suffix';
}

String generateReference(String prefix) {
  final now = DateTime.now();
  return '$prefix-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch % 100000}';
}
