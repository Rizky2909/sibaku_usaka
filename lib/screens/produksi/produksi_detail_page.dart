import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/produksi.dart';

class ProduksiDetailPage extends StatelessWidget {
  final Produksi produksi;
  const ProduksiDetailPage({super.key, required this.produksi});

  @override
  Widget build(BuildContext context) {
    final p = produksi;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.namaProduk,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEDEDED)),
            ),
            child: Column(
              children: [
                _Baris('Jumlah', '${fmtAngka(p.jumlah)} ${p.satuanHasil}'),
                _Baris('Tanggal', fmtTanggalJam(p.tanggal)),
                _Baris('Dicatat oleh', p.oleh),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Bahan yang dipakai',
              style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final b in p.bahan)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(b.namaBahan,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                  Text('${fmtAngka(b.jumlah)} ${b.satuan}',
                      style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  final String label;
  final String nilai;
  const _Baris(this.label, this.nilai);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style:
                    const TextStyle(fontSize: 13, color: AppColors.muted)),
          ),
          Expanded(
            child: Text(nilai,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}