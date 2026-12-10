import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/utils.dart';
import '../../models/bahan.dart';
import '../../models/riwayat_stok.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bahan_provider.dart';
import '../../widgets/status_chip.dart';
import '../bahan/bahan_detail_page.dart';

const _cAman = Color(0xFF4CAF50);
const _cMenipis = Color(0xFFF4C430);
const _cHampir = Color(0xFFF0742B);
const _cExpired = Color(0xFFE5322D);
const _cKosong = Color(0xFFD9D9D9);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final Stream<List<RiwayatStok>> _aktivitas;

  @override
  void initState() {
    super.initState();
    _aktivitas = context.read<BahanProvider>().riwayatTerbaru(limit: 5);
  }

  void _tampilNotifikasi(BahanProvider prov) {
    const urutan = [
      StatusBahan.kedaluwarsa,
      StatusBahan.kosong,
      StatusBahan.hampirKedaluwarsa,
      StatusBahan.menipis,
    ];
    final daftar = prov.bahan
        .where((b) => b.status != StatusBahan.aman)
        .toList()
      ..sort((a, b) =>
          urutan.indexOf(a.status).compareTo(urutan.indexOf(b.status)));

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Peringatan Stok',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: daftar.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('Semua stok dalam kondisi aman.'),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: daftar.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final b = daftar[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(b.nama,
                                style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              'Stok ${fmtAngka(b.stok)} ${b.satuan} · '
                              'Kedaluwarsa ${fmtTanggal(b.tanggalKadaluarsa)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: StatusChip(b.status),
                            onTap: () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BahanDetailPage(bahanId: b.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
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
    final user = context.watch<AuthProvider>().user;

    final total = prov.bahan.length;
    final aman = prov.jumlahStatus(StatusBahan.aman);
    final menipis = prov.jumlahStatus(StatusBahan.menipis);
    final hampir = prov.jumlahStatus(StatusBahan.hampirKedaluwarsa);
    final expired = prov.jumlahStatus(StatusBahan.kedaluwarsa);
    final kosong = prov.jumlahStatus(StatusBahan.kosong);
    final adaPeringatan = (menipis + hampir + expired + kosong) > 0;

    // TODO: sambungkan ke koleksi produksi setelah halaman Produksi dibuat.
    const produksiHariIni = 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EE),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              // Topbar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFCFCFCF)),
                      ),
                      child: const Icon(
                        Icons.grain,
                        size: 30,
                        color: Color(0xFFC98A3B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Dashboard',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1F1F1F),
                      ),
                    ),
                    const Spacer(),
                    _IconBtn(
                      icon: const Icon(
                        Icons.notifications_outlined,
                        size: 26,
                        color: Color(0xFF5B4B9A),
                      ),
                      onTap: () => _tampilNotifikasi(prov),
                      hasBadge: adaPeringatan,
                    ),
                  ],
                ),
              ),
              if (prov.memuat) const LinearProgressIndicator(minHeight: 2),
              if (prov.error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    prov.error!,
                    style: const TextStyle(color: _cExpired, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 14),

              // Hero banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB52E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE8A21F)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, ${user?.nama ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1F1F1F),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Kelola bahan baku dengan lebih mudah',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                color: const Color(0xFF1F1F1F)
                                    .withValues(alpha: 0.85),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD84A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF1F1F1F),
                            width: 2,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.bakery_dining_outlined,
                            size: 40,
                            color: Color(0xFF5A3A1A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Kartu statistik
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 2.15,
                  children: [
                    _StatCard(
                      label: 'Total Persediaan',
                      value: '$total',
                      unit: 'Item',
                      color: const Color(0xFF1D4ED8),
                      icon: const Icon(Icons.inventory_2_outlined),
                    ),
                    _StatCard(
                      label: 'Stok Menipis',
                      value: '$menipis',
                      unit: 'Item',
                      color: _cMenipis,
                      icon: const Icon(Icons.warning_amber_rounded),
                    ),
                    _StatCard(
                      label: 'Bahan Expired',
                      value: '$expired',
                      unit: 'Item',
                      color: _cExpired,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    _StatCard(
                      label: 'Produksi Hari Ini',
                      value: '$produksiHariIni',
                      unit: 'Item',
                      color: _cAman,
                      icon: const Icon(Icons.bakery_dining),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Ringkasan stok
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFCFCFCF),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Stok',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _Donut(
                            total: total,
                            segments: [
                              (_cAman, aman),
                              (_cMenipis, menipis),
                              (_cHampir, hampir),
                              (_cExpired, expired),
                              (_cKosong, kosong),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              children: [
                                _LegendItem(
                                    color: _cAman,
                                    name: 'Aman',
                                    count: '$aman'),
                                _LegendItem(
                                    color: _cMenipis,
                                    name: 'Menipis',
                                    count: '$menipis'),
                                _LegendItem(
                                    color: _cHampir,
                                    name: 'Hampir exp.',
                                    count: '$hampir'),
                                _LegendItem(
                                    color: _cExpired,
                                    name: 'Expired',
                                    count: '$expired'),
                                _LegendItem(
                                    color: _cKosong,
                                    name: 'Kosong',
                                    count: '$kosong'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Aktivitas terbaru
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      'Aktivitas Terbaru',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F1F1F),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => showSnack(
                          context, 'Halaman Riwayat Stok segera hadir'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'Lihat semua',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFF5922B),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StreamBuilder<List<RiwayatStok>>(
                  stream: _aktivitas,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return const Text('Gagal memuat aktivitas.');
                    }
                    if (!snap.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final list = snap.data!;
                    if (list.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFFCFCFCF), width: 2),
                        ),
                        child: Text(
                          'Belum ada aktivitas.',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: const Color(0xFF6B6B6B)),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final r in list) _AktivitasTile(r),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AktivitasTile extends StatelessWidget {
  final RiwayatStok r;
  const _AktivitasTile(this.r);

  String get _teks {
    switch (r.jenis) {
      case JenisRiwayat.masuk:
        return '${r.namaBahan} ditambahkan ${fmtAngka(r.jumlah)} ${r.satuan}';
      case JenisRiwayat.keluar:
        return '${r.namaBahan} dikurangi ${fmtAngka(r.jumlah)} ${r.satuan}';
      case JenisRiwayat.koreksi:
        return '${r.namaBahan} dikoreksi menjadi '
            '${fmtAngka(r.stokSetelah)} ${r.satuan}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = r.bertambah ? _cAman : _cExpired;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCFCFCF), width: 2),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 52,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                r.bertambah ? Icons.add_circle_outline : Icons.remove_circle_outline,
                size: 28,
                color: warna,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _teks,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${fmtWaktuLalu(r.tanggal)} · ${r.oleh}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: const Color(0xFF1F1F1F).withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final Icon icon;
  final VoidCallback onTap;
  final bool hasBadge;
  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.hasBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            icon,
            if (hasBadge)
              const Positioned(
                right: 0,
                top: 0,
                child: _BadgeDot(),
              ),
          ],
        ),
      ),
    );
  }
}

class _BadgeDot extends StatelessWidget {
  const _BadgeDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: _cExpired,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final Color color;
  final Icon icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCFCFCF), width: 2),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F1F1F),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF1F1F1F),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon.icon, size: 22, color: color),
          ),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  final int total;
  final List<(Color, int)> segments;
  const _Donut({required this.total, required this.segments});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(140, 140),
            painter: _DonutPainter(segments),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$total',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
              Text(
                'Total Item',
                style: GoogleFonts.poppins(
                  fontSize: 9,
                  color: const Color(0xFF6B6B6B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<(Color, int)> segments;
  _DonutPainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const radius = 63.0;
    const stroke = 14.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Cincin latar (tampil penuh bila belum ada data)
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFFEDEDED)
        ..strokeWidth = stroke
        ..style = PaintingStyle.stroke,
    );

    final total = segments.fold<int>(0, (s, e) => s + e.$2);
    if (total == 0) return;

    var mulai = -math.pi / 2;
    for (final (warna, jumlah) in segments) {
      if (jumlah == 0) continue;
      final sapuan = 2 * math.pi * jumlah / total;
      canvas.drawArc(
        rect,
        mulai,
        sapuan,
        false,
        Paint()
          ..color = warna
          ..strokeWidth = stroke
          ..style = PaintingStyle.stroke,
      );
      mulai += sapuan;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      !listEquals(old.segments, segments);
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String name;
  final String count;
  const _LegendItem({
    required this.color,
    required this.name,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: const Color(0xFF1F1F1F),
              ),
            ),
          ),
          Text(
            count,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F1F1F),
            ),
          ),
        ],
      ),
    );
  }
}