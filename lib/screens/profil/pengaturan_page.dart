import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';

class PengaturanPage extends StatelessWidget {
  const PengaturanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pengaturan',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Baris(
            icon: Icons.notifications_active_outlined,
            judul: 'Batas peringatan kedaluwarsa',
            nilai: '${AppConfig.hariPeringatanKedaluwarsa} hari sebelum tanggal kedaluwarsa',
          ),
          _Baris(
            icon: Icons.storefront_outlined,
            judul: 'Aplikasi',
            nilai: AppConfig.namaApp,
          ),
          _Baris(
            icon: Icons.info_outline,
            judul: 'Versi',
            nilai: '1.0.0',
          ),
          _Baris(
            icon: Icons.business_outlined,
            judul: 'Tentang',
            nilai: AppConfig.subjudul,
          ),
        ],
      ),
    );
  }
}

class _Baris extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String nilai;
  const _Baris({required this.icon, required this.judul, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.brown),
        title: Text(judul,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        subtitle: Text(nilai,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.text)),
      ),
    );
  }
}