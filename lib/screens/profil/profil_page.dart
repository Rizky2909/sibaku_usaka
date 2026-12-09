import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _Topbar(),
          const SizedBox(height: 26),
          _ProfileSection(user: user),
          const SizedBox(height: 10),
          _MenuList(auth: auth),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: const _BottomNav(),
    );
  }
}

class _Topbar extends StatelessWidget {
  const _Topbar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF111111)),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Color(0xFF111111),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Profil Akun',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF111111),
            ),
          ),
          const Spacer(),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF111111).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.settings,
              color: Color(0xFF111111),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final AppUser? user;
  const _ProfileSection({this.user});

  @override
  Widget build(BuildContext context) {
    final nama = user?.nama ?? 'Admin';
    final peran = user?.peran.label ?? 'Pemilik';
    final email = user?.email ?? 'admin@gmail.com';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFD9D9D9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFBDBDBD), width: 2),
            ),
            child: const Center(
              child: Icon(
                Icons.person,
                size: 76,
                color: Color(0xFF111111),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111111),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  peran,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF111111),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF111111),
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

class _MenuList extends StatelessWidget {
  final AuthProvider auth;
  const _MenuList({required this.auth});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          _MenuItem(
            icon: Icons.person_outline,
            label: 'Informasi Akun',
            onTap: () {},
          ),
          _MenuItem(
            icon: Icons.lock_outline,
            label: 'Ubah Password',
            onTap: () {},
          ),
          _MenuItem(
            icon: Icons.settings_outlined,
            label: 'Pengaturan',
            onTap: () {},
          ),
          _MenuItem(
            icon: Icons.help_outline,
            label: 'Bantuan & Dukungan',
            onTap: () {},
          ),
          _MenuItem(
            icon: Icons.logout,
            label: 'Keluar',
            isDestructive: true,
            onTap: () async {
              await auth.keluar();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: isDestructive
            ? const Color(0xFFE5322D).withValues(alpha: 0.1)
            : const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
        leading: Icon(
          icon,
          size: 24,
          color: isDestructive ? const Color(0xFFE5322D) : const Color(0xFF111111),
        ),
        title: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDestructive ? const Color(0xFFE5322D) : const Color(0xFF111111),
          ),
        ),
        trailing: isDestructive
            ? null
            : const Icon(
                Icons.chevron_right,
                color: Color(0xFF111111),
                size: 22,
              ),
        onTap: onTap,
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
              active: false,
              color: const Color(0xFFF5922B),
              onTap: () {},
            ),
          ),
          Expanded(
            child: _NavTab(
              icon: Icons.inventory_2_outlined,
              activeIcon: Icons.inventory_2,
              label: 'Bahan Baku',
              active: false,
              color: const Color(0xFF111111),
              onTap: () {},
            ),
          ),
          _FAB(onTap: () {}),
          Expanded(
            child: _NavTab(
              icon: Icons.bakery_dining_outlined,
              activeIcon: Icons.bakery_dining,
              label: 'Produksi',
              active: false,
              color: const Color(0xFF111111),
              onTap: () {},
            ),
          ),
          Expanded(
            child: _NavTab(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: 'Akun',
              active: true,
              color: const Color(0xFF8A8A8A),
              onTap: () {},
            ),
          ),
        ],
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
            color: active ? color : color,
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
