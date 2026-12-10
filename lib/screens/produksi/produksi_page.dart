import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/produksi.dart';
import '../../providers/auth_provider.dart';
import '../../providers/produksi_provider.dart';
import 'catat_produksi_page.dart';
import 'kelola_resep_page.dart';
import 'produksi_detail_page.dart';

class ProduksiPage extends StatelessWidget {
  const ProduksiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ProduksiProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text('Produksi',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CatatProduksiPage()),
                  ),
                  icon: const Icon(Icons.bakery_dining_outlined),
                  label: const Text('Catat Produksi'),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.brown,
                      side: const BorderSide(color: AppColors.amber),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const KelolaResepPage()),
                    ),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Kelola Resep'),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Riwayat Produksi',
                  style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ),
          Expanded(child: _isi(context, prov)),
        ],
      ),
    );
  }

  Widget _isi(BuildContext context, ProduksiProvider prov) {
    if (prov.memuat) return const Center(child: CircularProgressIndicator());
    if (prov.error != null) {
      return Center(
          child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(prov.error!, textAlign: TextAlign.center),
      ));
    }
    if (prov.produksi.isEmpty) {
      return const Center(
        child: Text('Belum ada produksi.',
            style: TextStyle(color: AppColors.muted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: prov.produksi.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _ProduksiCard(prov.produksi[i]),
    );
  }
}

class _ProduksiCard extends StatelessWidget {
  final Produksi p;
  const _ProduksiCard(this.p);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProduksiDetailPage(produksi: p)),
        ),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEDEDED)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.bakery_dining_outlined,
                    color: AppColors.brown),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.namaProduk,
                        style: GoogleFonts.poppins(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    Text('${fmtAngka(p.jumlah)} ${p.satuanHasil}',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('${fmtWaktuLalu(p.tanggal)} · ${p.oleh}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}