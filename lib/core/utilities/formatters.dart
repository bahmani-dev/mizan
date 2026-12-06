import 'package:intl/intl.dart';

// Latin digits are used on purpose so amounts stay unambiguous in en / Dari / Pashto.
final _amount = NumberFormat('#,##0.##', 'en');
final _small = NumberFormat('#,##0.######', 'en');
final _rate = NumberFormat('#,##0.######', 'en');
final _dateTime = DateFormat('yyyy-MM-dd HH:mm', 'en');

String formatAmount(double v) => v.abs() >= 1 || v == 0 ? _amount.format(v) : _small.format(v);
String formatRate(double v) => _rate.format(v);
String formatDateTime(DateTime d) => _dateTime.format(d.toLocal());
