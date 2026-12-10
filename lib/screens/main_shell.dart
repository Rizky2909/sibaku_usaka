import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'bahan/bahan_form_page.dart';
import 'bahan/bahan_page.dart';
import 'dashboard/dashboard_page.dart';
import 'produksi/catat_produksi_page.dart';
import 'produksi/produksi_page.dart';
import 'profil/profil_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const DashboardPage(),
      const BahanPage(),
      const PlaceholderPage(title: 'Tambah'),
      const ProduksiPage(),
      const ProfilPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: _BottomNav(
        index: _index,
        onTap: (i) {
          if (i == 2) {
            _showTambahBottomSheet(context);
          } else {
            setState(() => _index = i);
          }
        },
      ),
    );
  }

  void _showTambahBottomSheet(BuildContext context) {
    final isAdmin = context.read<AuthProvider>().isAdmin;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tambah Data',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F1F1F),
                ),
              ),
              const SizedBox(height: 20),
              if (isAdmin) ...[
                _BottomSheetItem(
                  icon: Icons.add_box_outlined,
                  label: 'Tambah Bahan Baku',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BahanFormPage(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
              ],
              _BottomSheetItem(
                icon: Icons.bakery_dining_outlined,
                label: 'Catat Produksi Kue',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CatatProduksiPage(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 8),
      child: Container(
        margin: const EdgeInsets.fromLTRB(8, 0, 8, 0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5E5E5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _NavTab(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Dashboard',
                active: index == 0,
                color: const Color(0xFFF5922B),
                onTap: () => onTap(0),
              ),
            ),
            Expanded(
              child: _NavTab(
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2,
                label: 'Bahan Baku',
                active: index == 1,
                color: const Color(0xFF111111),
                onTap: () => onTap(1),
              ),
            ),
            _FAB(onTap: () => onTap(2)),
            Expanded(
              child: _NavTab(
                icon: Icons.bakery_dining_outlined,
                activeIcon: Icons.bakery_dining,
                label: 'Produksi',
                active: index == 3,
                color: const Color(0xFF111111),
                onTap: () => onTap(3),
              ),
            ),
            Expanded(
              child: _NavTab(
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Akun',
                active: index == 4,
                color: const Color(0xFF8A8A8A),
                onTap: () => onTap(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;
  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? activeIcon : icon,
            size: 34,
            color: color,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: active ? color : const Color(0xFF111111),
            ),
          ),
        ],
      ),
    );
  }
}

class _FAB extends StatelessWidget {
  final VoidCallback onTap;
  const _FAB({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(31),
      child: Container(
        width: 62,
        height: 62,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: const BoxDecoration(
          color: Color(0xFFF7B010),
          shape: BoxShape.circle,
        ),
        child: const Center(
          child: Icon(
            Icons.add,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;
  const PlaceholderPage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EFE3),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Color(0xFFF7B010)),
            const SizedBox(height: 16),
            Text(
              '$title (coming soon)',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF5A2E12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomSheetItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _BottomSheetItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCFCFCF)),
      ),
      child: ListTile(
        leading: Icon(icon, size: 24, color: const Color(0xFF5A2E12)),
        title: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1F1F1F),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Color(0xFF5A2E12),
          size: 20,
        ),
        onTap: onTap,
      ),
    );
  }
}