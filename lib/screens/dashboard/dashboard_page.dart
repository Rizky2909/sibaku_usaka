import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EE),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 110),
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
                          onTap: () {},
                          hasBadge: true,
                        ),
                      ],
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
                                  'Halo, Admin',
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
                                    color: const Color(0xFF1F1F1F).withValues(
                                      alpha: 0.85,
                                    ),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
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
                  // Stats cards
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
                          value: '125',
                          unit: 'Item',
                          color: const Color(0xFF1D4ED8),
                          icon: const Icon(
                            Icons.inventory_2_outlined,
                            size: 40,
                            color: Color(0xFF1D4ED8),
                          ),
                        ),
                        _StatCard(
                          label: 'Stok Menipis',
                          value: '12',
                          unit: 'Item',
                          color: const Color(0xFFF4C430),
                          icon: const Icon(
                            Icons.warning_amber_rounded,
                            size: 40,
                            color: Color(0xFFF4C430),
                          ),
                          underlineUnit: true,
                        ),
                        _StatCard(
                          label: 'Bahan Expired',
                          value: '3',
                          unit: 'Item',
                          color: const Color(0xFFE5322D),
                          icon: const Icon(
                            Icons.remove_circle_outline,
                            size: 40,
                            color: Color(0xFFE5322D),
                          ),
                        ),
                        _StatCard(
                          label: 'Produksi Hari Ini',
                          value: '4',
                          unit: 'Item',
                          color: const Color(0xFF4CAF50),
                          icon: const Icon(
                            Icons.bakery_dining,
                            size: 40,
                            color: Color(0xFF4CAF50),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Panel: Ringkasan Stok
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
                              const _Donut(),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  children: [
                                    _LegendItem(
                                      color: const Color(0xFF4CAF50),
                                      name: 'Aman',
                                      count: '90',
                                    ),
                                    _LegendItem(
                                      color: const Color(0xFFF4C430),
                                      name: 'Menipis',
                                      count: '12',
                                    ),
                                    _LegendItem(
                                      color: const Color(0xFFE5322D),
                                      name: 'Expired',
                                      count: '3',
                                    ),
                                    _LegendItem(
                                      color: const Color(0xFFD9D9D9),
                                      name: 'Kosong',
                                      count: '0',
                                    ),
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
                  // Aktivitas Terbaru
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
                          onPressed: () {},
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
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFCFCFCF),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2D9B0),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.grain,
                                size: 30,
                                color: Color(0xFFC98A3B),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tepung Terigu ditambahkan 10 Kg',
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF1F1F1F),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '2 Menit yang lalu',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: const Color(0xFF1F1F1F)
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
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
                right: 6,
                top: 6,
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
        color: const Color(0xFFE5322D),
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
  final bool underlineUnit;

  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
    this.underlineUnit = false,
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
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
                        if (underlineUnit)
                          Text(
                            unit,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: const Color(0xFF1F1F1F),
                              decoration: TextDecoration.underline,
                              decorationColor: const Color(0xFF1D4ED8),
                              decorationThickness: 2,
                            ),
                          )
                        else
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
                child: Icon(
                  icon.icon,
                  size: 20,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Donut extends StatelessWidget {
  const _Donut();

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
            painter: _DonutPainter(),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '125',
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
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 63.0;
    final strokeWidth = 14.0;

    // Background ring (grey)
    final paintBg = Paint()
      ..color = const Color(0xFFD9D9D9)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, paintBg);

    // Segments (start at top, go clockwise)
    final startAngle = -3.14159265 / 2;
    final segments = <(Color, double)>[
      (const Color(0xFF4CAF50), 62), // Aman 62%
      (const Color(0xFFF4C430), 22), // Menipis 22%
      (const Color(0xFFF0742B), 8), // Expired 8%
      (const Color(0xFFD9D9D9), 8), // Kosong 8%
    ];
    var current = startAngle;
    for (final (color, pct) in segments) {
      final sweep = (pct * 3.14159265 / 180) * (360 / 100);
      final paint = Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        current,
        sweep,
        false,
        paint,
      );
      current += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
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
