import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// UI Feedback: SnackBar
void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

final _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
String formatRupiah(double v) => _rupiah.format(v);

String formatTanggal(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

String formatAngka(double v, {int digits = 2}) {
  final s = v.toStringAsFixed(digits);
  return s.contains('.') ? s.replaceAll(RegExp(r'\.?0+$'), '') : s;
}
