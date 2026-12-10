import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/bahan.dart';
import '../../models/resep.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bahan_provider.dart';
import '../../providers/produksi_provider.dart';
import '../../widgets/status_chip.dart';

class CatatProduksiPage extends StatefulWidget {
  const CatatProduksiPage({super.key});

  @override
  State<CatatProduksiPage> createState() => _CatatProduksiPageState();
}

class _CatatProduksiPageState extends State<CatatProduksiPage> {
  String? _resepId;
  final _jumlah = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  double? get _jml {
    final n = parseAngka(_jumlah.text);
    return (n == null || n <= 0) ? null : n;
  }

  void _pilih(String? id, ProduksiProvider prov) {
    setState(() {
      _resepId = id;
      final r = prov.resepById(id);
      if (r != null) _jumlah.text = fmtInput(r.hasil);
    });
  }

  /// Daftar bahan yang kurang, kosong bila semua cukup.
  List<String> _kurang(Resep r, double j, BahanProvider bahan) {
    final hasil = <String>[];
    for (final rb in r.bahan) {
      final b = bahan.bahanById(rb.bahanId);
      final perlu = r.perlu(rb, j);
      if (b == null) {
        hasil.add('${rb.namaBahan}: bahan sudah dihapus');
      } else if (b.stok + 1e-9 < perlu) {
        hasil.add(
            '${b.nama}: kurang ${fmtAngka(bulat6(perlu - b.stok))} ${b.satuan}');
      }
    }
    return hasil;
  }

  Future<void> _info(String judul, String isi) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(judul),
        content: Text(isi),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _simpan() async {
    final produksi = context.read<ProduksiProvider>();
    final bahan = context.read<BahanProvider>();
    final user = context.read<AuthProvider>().user!;
    final r = produksi.resepById(_resepId);
    final j = _jml;

    if (r == null) {
      showSnack(context, 'Pilih produk terlebih dahulu', error: true);
      return;
    }
    if (j == null) {
      showSnack(context, 'Masukkan jumlah produksi yang valid', error: true);
      return;
    }

    final kurang = _kurang(r, j, bahan);
    if (kurang.isNotEmpty) {
      await _info('Bahan tidak mencukupi',
          '${kurang.map((e) => '• $e').join('\n')}\n\nStok tidak diubah.');
      return;
    }

    final ya = await konfirmasi(
      context,
      judul: 'Catat produksi?',
      isi: '${r.nama} · ${fmtAngka(j)} ${r.satuanHasil}\n'
          'Stok bahan akan berkurang otomatis.',
      ya: 'Catat',
    );
    if (!ya || !mounted) return;

    setState(() => _sibuk = true);
    final err =
        await produksi.catatProduksi(resep: r, jumlah: j, oleh: user);
    if (!mounted) return;
    setState(() => _sibuk = false);

    if (err != null) {
      await _info('Produksi gagal', err);
      return;
    }
    showSnack(context, 'Produksi berhasil dicatat');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final produksi = context.watch<ProduksiProvider>();
    final bahan = context.watch<BahanProvider>();
    final r = produksi.resepById(_resepId);
    final j = _jml;
    final kurang = (r != null && j != null) ? _kurang(r, j, bahan) : <String>[];

    return Scaffold(
      appBar: AppBar(
        title: Text('Catat Produksi',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _label('Produk / Rasa'),
          if (produksi.resep.isEmpty)
            const Text(
              'Belum ada resep. Minta Admin menambahkan resep di '
              'Produksi > Kelola Resep.',
              style: TextStyle(color: AppColors.muted),
            )
          else
            DropdownButtonFormField<String>(
              value: r?.id,
              isExpanded: true,
              hint: const Text('Pilih produk'),
              items: [
                for (final x in produksi.resep)
                  DropdownMenuItem(value: x.id, child: Text(x.nama)),
              ],
              onChanged: (v) => _pilih(v, produksi),
            ),
          if (r != null) ...[
            _label('Jumlah produksi (${r.satuanHasil})'),
            TextField(
              controller: _jumlah,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Contoh: ${fmtAngka(r.hasil)}',
                helperText:
                    '1 resep = ${fmtAngka(r.hasil)} ${r.satuanHasil}',
                suffixText: r.satuanHasil,
              ),
            ),
            const SizedBox(height: 18),
            Text('Kebutuhan bahan',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final rb in r.bahan)
              _BarisBahan(
                nama: rb.namaBahan,
                satuan: rb.satuan,
                perlu: j == null ? null : r.perlu(rb, j),
                bahan: bahan.bahanById(rb.bahanId),
              ),
            if (j != null) ...[
              const SizedBox(height: 4),
              Text(
                kurang.isEmpty
                    ? 'Semua bahan mencukupi.'
                    : 'Ada ${kurang.length} bahan yang kurang.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: kurang.isEmpty
                      ? AppColors.aman
                      : AppColors.kedaluwarsa,
                ),
              ),
            ],
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: (_sibuk || r == null) ? null : _simpan,
            child: _sibuk
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Text('Catat Produksi'),
          ),
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.brown)),
      );
}

class _BarisBahan extends StatelessWidget {
  final String nama;
  final String satuan;
  final double? perlu;
  final Bahan? bahan;
  const _BarisBahan({
    required this.nama,
    required this.satuan,
    required this.perlu,
    required this.bahan,
  });

  @override
  Widget build(BuildContext context) {
    final tersedia = bahan?.stok ?? 0;
    final cukup = perlu != null && bahan != null && tersedia + 1e-9 >= perlu!;
    final tampilPeringatan = bahan != null &&
        (bahan!.status == StatusBahan.kedaluwarsa ||
            bahan!.status == StatusBahan.hampirKedaluwarsa);

    return Container(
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(nama,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                    if (tampilPeringatan) ...[
                      const SizedBox(width: 6),
                      StatusChip(bahan!.status),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  perlu == null
                      ? 'Tersedia ${fmtAngka(tersedia)} $satuan'
                      : 'Perlu ${fmtAngka(perlu!)} $satuan · '
                          'Tersedia ${fmtAngka(tersedia)} $satuan',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.muted),
                ),
                if (perlu != null && !cukup)
                  Text(
                    bahan == null
                        ? 'Bahan sudah dihapus'
                        : 'Kurang ${fmtAngka(bulat6(perlu! - tersedia))} $satuan',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.kedaluwarsa),
                  ),
              ],
            ),
          ),
          if (perlu != null)
            Icon(
              cukup ? Icons.check_circle : Icons.cancel,
              color: cukup ? AppColors.aman : AppColors.kedaluwarsa,
            ),
        ],
      ),
    );
  }
}