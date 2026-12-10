import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/bahan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bahan_provider.dart';
import '../../widgets/status_chip.dart';
import 'bahan_detail_page.dart';
import 'bahan_form_page.dart';

class BahanPage extends StatefulWidget {
  const BahanPage({super.key});

  @override
  State<BahanPage> createState() => _BahanPageState();
}

class _BahanPageState extends State<BahanPage> {
  final _cari = TextEditingController();
  StatusBahan? _filter;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _pilihFilter() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Filter status',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _filter == null,
                    onSelected: (_) {
                      setState(() => _filter = null);
                      Navigator.pop(ctx);
                    },
                  ),
                  for (final s in StatusBahan.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: _filter == s,
                      onSelected: (_) {
                        setState(() => _filter = s);
                        Navigator.pop(ctx);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BahanProvider>();
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final q = _cari.text.trim().toLowerCase();
    final daftar = prov.bahan.where((b) {
      final cocokNama = q.isEmpty || b.nama.toLowerCase().contains(q);
      final cocokStatus = _filter == null || b.status == _filter;
      return cocokNama && cocokStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Bahan Baku',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cari,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Cari disini...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: q.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _cari.clear();
                                setState(() {});
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _pilihFilter,
                  style: IconButton.styleFrom(
                    backgroundColor:
                        _filter == null ? Colors.white : AppColors.amber,
                    foregroundColor: AppColors.brown,
                    side: const BorderSide(color: AppColors.line),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.filter_alt_outlined),
                ),
              ],
            ),
          ),
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BahanFormPage()),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ),
          Expanded(child: _isi(prov, daftar)),
        ],
      ),
    );
  }

  Widget _isi(BahanProvider prov, List<Bahan> daftar) {
    if (prov.memuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (prov.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(prov.error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (daftar.isEmpty) {
      return Center(
        child: Text(
          prov.bahan.isEmpty
              ? 'Belum ada bahan baku.'
              : 'Bahan tidak ditemukan.',
          style: const TextStyle(color: AppColors.muted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: daftar.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final b = daftar[i];
        return _BahanCard(
          bahan: b,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BahanDetailPage(bahanId: b.id)),
          ),
        );
      },
    );
  }
}

class _BahanCard extends StatelessWidget {
  final Bahan bahan;
  final VoidCallback onTap;
  const _BahanCard({required this.bahan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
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
                child: const Icon(Icons.inventory_2_outlined,
                    color: AppColors.brown),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bahan.nama,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                        StatusChip(bahan.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _Info(
                            label: 'Stok',
                            nilai:
                                '${fmtAngka(bahan.stok)} ${bahan.satuan}'),
                        const SizedBox(width: 24),
                        _Info(
                            label: 'Kedaluwarsa',
                            nilai: fmtTanggal(bahan.tanggalKadaluarsa)),
                      ],
                    ),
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

class _Info extends StatelessWidget {
  final String label;
  final String nilai;
  const _Info({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        Text(nilai,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}