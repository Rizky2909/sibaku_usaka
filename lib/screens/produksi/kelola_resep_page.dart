import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/resep.dart';
import '../../providers/auth_provider.dart';
import '../../providers/produksi_provider.dart';
import 'resep_form_page.dart';

class KelolaResepPage extends StatelessWidget {
  const KelolaResepPage({super.key});

  Future<void> _isiDataAwal(BuildContext context) async {
    final prov = context.read<ProduksiProvider>();
    final user = context.read<AuthProvider>().user!;
    final ya = await konfirmasi(
      context,
      judul: 'Isi data awal?',
      isi: 'Membuat bahan (stok 0) dan resep Bolu Original, Bolu Tape, dan '
          'Bolu Pandan. Data yang sudah ada tidak diubah.',
      ya: 'Isi',
    );
    if (!ya || !context.mounted) return;
    final err = await prov.isiDataAwal(user);
    if (!context.mounted) return;
    showSnack(context, err ?? 'Data awal berhasil dibuat', error: err != null);
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final prov = context.watch<ProduksiProvider>();

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Hanya Admin yang dapat mengelola resep.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Kelola Resep',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
        actions: [
          IconButton(
            tooltip: 'Isi data awal',
            icon: const Icon(Icons.auto_fix_high),
            onPressed: () => _isiDataAwal(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ResepFormPage()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Resep'),
          ),
          const SizedBox(height: 12),
          if (prov.memuat)
            const Center(child: CircularProgressIndicator())
          else if (prov.resep.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEDEDED)),
              ),
              child: Column(
                children: [
                  const Text('Belum ada resep.',
                      style: TextStyle(color: AppColors.muted)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _isiDataAwal(context),
                    icon: const Icon(Icons.auto_fix_high),
                    label: const Text('Isi data awal (Bolu)'),
                  ),
                ],
              ),
            )
          else
            for (final r in prov.resep) _ResepCard(r),
        ],
      ),
    );
  }
}

class _ResepCard extends StatelessWidget {
  final Resep r;
  const _ResepCard(this.r);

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
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: const Icon(Icons.menu_book_outlined, color: AppColors.brown),
        title: Text(r.nama,
            style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.w600)),
        subtitle: Text(
            '1 resep = ${fmtAngka(r.hasil)} ${r.satuanHasil} · ${r.bahan.length} bahan'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ResepFormPage(resep: r)),
        ),
      ),
    );
  }
}