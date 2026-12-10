import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';

class BantuanPage extends StatelessWidget {
  const BantuanPage({super.key});

  static const _faq = <(String, String)>[
    (
      'Bagaimana menambah bahan baku?',
      'Hanya Admin yang bisa menambah bahan. Buka tab Bahan Baku lalu tekan '
          'tombol Tambah, atau tekan tombol + di tengah bar bawah. Isi nama, '
          'jumlah stok, satuan, dan tanggal kedaluwarsa, lalu Simpan.'
    ),
    (
      'Bagaimana mengubah jumlah stok?',
      'Buka detail bahan, lalu tekan Ubah Stok. Pilih Masuk untuk menambah, '
          'Keluar untuk mengurangi, atau Koreksi untuk menyesuaikan dengan '
          'stok sebenarnya. Setiap perubahan tercatat di riwayat.'
    ),
    (
      'Apa arti status pada bahan?',
      'Aman: stok cukup. Menipis: stok sudah di bawah atau sama dengan stok '
          'minimum. Hampir kedaluwarsa: sisa ${AppConfig.hariPeringatanKedaluwarsa} hari atau kurang. '
          'Kedaluwarsa: tanggal sudah lewat. Kosong: stok habis.'
    ),
    (
      'Apa perbedaan Admin dan Karyawan?',
      'Admin dapat mengelola bahan baku dan melihat semua data. Karyawan '
          'dapat melihat stok dan mencatat produksi, tetapi tidak dapat '
          'menambah, mengubah, atau menghapus bahan.'
    ),
    (
      'Lupa atau ingin mengganti password?',
      'Untuk mengganti, buka Akun > Ubah Password. Jika lupa password, '
          'hubungi Admin/Pemilik usaha.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bantuan & Dukungan',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (tanya, jawab) in _faq)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                  childrenPadding:
                      const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Text(tanya,
                      style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  children: [
                    Text(jawab,
                        style: const TextStyle(fontSize: 13, height: 1.5)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}