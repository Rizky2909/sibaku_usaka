import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/bahan.dart';
import '../../models/riwayat_stok.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bahan_provider.dart';
import '../../widgets/status_chip.dart';
import 'bahan_form_page.dart';

class BahanDetailPage extends StatefulWidget {
  final String bahanId;
  const BahanDetailPage({super.key, required this.bahanId});

  @override
  State<BahanDetailPage> createState() => _BahanDetailPageState();
}

class _BahanDetailPageState extends State<BahanDetailPage> {
  late final Stream<List<RiwayatStok>> _riwayat;

  @override
  void initState() {
    super.initState();
    _riwayat = context.read<BahanProvider>().riwayatBahan(widget.bahanId);
  }

  Future<void> _ubahStok(Bahan b) async {
    final user = context.read<AuthProvider>().user!;
    final prov = context.read<BahanProvider>();
    var jenis = JenisRiwayat.masuk;
    final jml = TextEditingController();
    final ket = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Ubah Stok'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<JenisRiwayat>(
                  segments: const [
                    ButtonSegment(
                        value: JenisRiwayat.masuk, label: Text('Masuk')),
                    ButtonSegment(
                        value: JenisRiwayat.keluar, label: Text('Keluar')),
                    ButtonSegment(
                        value: JenisRiwayat.koreksi, label: Text('Koreksi')),
                  ],
                  selected: {jenis},
                  onSelectionChanged: (s) => setS(() => jenis = s.first),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: jml,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: jenis == JenisRiwayat.koreksi
                        ? 'Stok sebenarnya (${b.satuan})'
                        : 'Jumlah (${b.satuan})',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ket,
                  decoration: const InputDecoration(
                      labelText: 'Keterangan (opsional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(88, 40)),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    final jumlah = parseAngka(jml.text);
    final keterangan = ket.text;
    jml.dispose();
    ket.dispose();
    if (ok != true || !mounted) return;

    final valid = jumlah != null &&
        (jenis == JenisRiwayat.koreksi ? jumlah >= 0 : jumlah > 0);
    if (!valid) {
      showSnack(context, 'Masukkan jumlah yang valid', error: true);
      return;
    }

    final err = await prov.ubahStok(
      bahanId: b.id,
      jenis: jenis,
      jumlah: jumlah,
      keterangan: keterangan,
      oleh: user,
    );
    if (!mounted) return;
    if (err != null) {
      showSnack(context, err, error: true);
    } else {
      showSnack(context, 'Stok diperbarui');
    }
  }

  Future<void> _hapus(Bahan b) async {
    final ya = await konfirmasi(
      context,
      judul: 'Hapus bahan?',
      isi: '"${b.nama}" akan dihapus. Riwayat stoknya tetap tersimpan.',
      ya: 'Hapus',
      bahaya: true,
    );
    if (!ya || !mounted) return;
    final err = await context.read<BahanProvider>().hapus(b.id);
    if (!mounted) return;
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, 'Bahan dihapus');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BahanProvider>().bahanById(widget.bahanId);
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    if (b == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Bahan tidak ditemukan')),
      );
    }

    final sisa = b.sisaHari;
    final infoSisa = sisa == null
        ? ''
        : sisa < 0
            ? ' (lewat ${-sisa} hari)'
            : sisa == 0
                ? ' (hari ini)'
                : ' ($sisa hari lagi)';

    return Scaffold(
      appBar: AppBar(
        title: Text(b.nama,
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
        actions: [
          if (isAdmin) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => BahanFormPage(bahan: b)),
              ),
            ),
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _hapus(b),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Kartu(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stok saat ini',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                      Text('${fmtAngka(b.stok)} ${b.satuan}',
                          style: GoogleFonts.poppins(
                              fontSize: 26, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                StatusChip(b.status),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Kartu(
            child: Column(
              children: [
                _Baris('Satuan', b.satuan),
                _Baris('Stok minimum',
                    '${fmtAngka(b.stokMinimum)} ${b.satuan}'),
                _Baris('Kedaluwarsa',
                    '${fmtTanggal(b.tanggalKadaluarsa)}$infoSisa'),
                _Baris('Harga satuan', fmtRupiah(b.hargaSatuan)),
                _Baris('Keterangan',
                    b.keterangan.isEmpty ? '-' : b.keterangan),
                _Baris('Dibuat oleh', b.dibuatOleh.isEmpty ? '-' : b.dibuatOleh),
              ],
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _ubahStok(b),
              icon: const Icon(Icons.swap_vert),
              label: const Text('Ubah Stok'),
            ),
          ],
          const SizedBox(height: 20),
          Text('Riwayat Perubahan',
              style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          StreamBuilder<List<RiwayatStok>>(
            stream: _riwayat,
            builder: (context, snap) {
              if (snap.hasError) {
                return const Text('Gagal memuat riwayat.');
              }
              if (!snap.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return const Text('Belum ada riwayat.',
                    style: TextStyle(color: AppColors.muted));
              }
              return Column(
                children: [for (final r in list) _RiwayatTile(r)],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Kartu extends StatelessWidget {
  final Widget child;
  const _Kartu({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDEDED)),
      ),
      child: child,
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

class _RiwayatTile extends StatelessWidget {
  final RiwayatStok r;
  const _RiwayatTile(this.r);

  @override
  Widget build(BuildContext context) {
    final warna = r.bertambah ? AppColors.aman : AppColors.kedaluwarsa;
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
          CircleAvatar(
            radius: 16,
            backgroundColor: warna,
            child: Icon(r.bertambah ? Icons.add : Icons.remove,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${r.jenis.label}: ${fmtAngka(r.jumlah)} ${r.satuan}',
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  'Stok ${fmtAngka(r.stokSebelum)} → ${fmtAngka(r.stokSetelah)}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.muted),
                ),
                if (r.keterangan.isNotEmpty)
                  Text(r.keterangan, style: const TextStyle(fontSize: 12)),
                Text(
                  '${r.oleh} · ${fmtTanggalJam(r.tanggal)}',
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}