import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String fmtTanggal(DateTime? d) =>
    d == null ? '-' : DateFormat('d MMM yyyy', 'id_ID').format(d);

String fmtTanggalJam(DateTime d) =>
    DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(d);

String fmtAngka(double v) => NumberFormat('#,##0.###', 'id_ID').format(v);

/// Pembulatan 6 desimal, menghindari sisa seperti 0.30000000000000004.
double bulat6(double v) => (v * 1000000).round() / 1000000;

/// Angka untuk mengisi kolom input (tanpa pemisah ribuan).
String fmtInput(double v) {
  final s = bulat6(v).toString();
  final bersih = s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  return bersih.replaceAll('.', ',');
}

/// Menerima "1,5" maupun "1.5". Mengembalikan null bila bukan angka.
double? parseAngka(String s) => double.tryParse(s.trim().replaceAll(',', '.'));

void showSnack(BuildContext context, String pesan, {bool error = false}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(pesan),
      backgroundColor: error ? Colors.red.shade700 : null,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

Future<bool> konfirmasi(
  BuildContext context, {
  required String judul,
  required String isi,
  String ya = 'Ya',
  bool bahaya = false,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(judul),
      content: Text(isi),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(88, 40),
            backgroundColor: bahaya ? Colors.red.shade700 : null,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ya),
        ),
      ],
    ),
  );
  return hasil ?? false;
}

String fmtRupiah(double v) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
).format(v);

DateTime hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);

String fmtWaktuLalu(DateTime d) {
  final selisih = DateTime.now().difference(d);
  if (selisih.inMinutes < 1) return 'Baru saja';
  if (selisih.inMinutes < 60) return '${selisih.inMinutes} menit yang lalu';
  if (selisih.inHours < 24) return '${selisih.inHours} jam yang lalu';
  if (selisih.inDays < 7) return '${selisih.inDays} hari yang lalu';
  return fmtTanggalJam(d);
}
