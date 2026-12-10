import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import 'bantuan_page.dart';
import 'informasi_akun_page.dart';
import 'pengaturan_page.dart';
import 'ubah_password_page.dart';

class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  void _buka(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _keluar(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final ya = await konfirmasi(
      context,
      judul: 'Keluar dari akun?',
      isi: 'Anda perlu masuk lagi untuk memakai aplikasi.',
      ya: 'Keluar',
      bahaya: true,
    );
    if (!ya) return;
    await auth.keluar();
    navigator.popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Profil Akun',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF111111),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Pengaturan',
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => _buka(context, const PengaturanPage()),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _ProfileSection(user: user),
              const SizedBox(height: 24),
              _MenuItem(
                icon: Icons.person_outline,
                label: 'Informasi Akun',
                onTap: () => _buka(context, const InformasiAkunPage()),
              ),
              _MenuItem(
                icon: Icons.lock_outline,
                label: 'Ubah Password',
                onTap: () => _buka(context, const UbahPasswordPage()),
              ),
              _MenuItem(
                icon: Icons.settings_outlined,
                label: 'Pengaturan',
                onTap: () => _buka(context, const PengaturanPage()),
              ),
              _MenuItem(
                icon: Icons.help_outline,
                label: 'Bantuan & Dukungan',
                onTap: () => _buka(context, const BantuanPage()),
              ),
              _MenuItem(
                icon: Icons.logout,
                label: 'Keluar',
                isDestructive: true,
                onTap: () => _keluar(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final AppUser? user;
  const _ProfileSection({this.user});

  @override
  Widget build(BuildContext context) {
    final nama = user?.nama ?? '-';
    final peran = user?.peran.label ?? '-';
    final email = user?.email ?? '-';
    final username = user?.username ?? '';

    return Row(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: const Color(0xFFD9D9D9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFBDBDBD), width: 2),
          ),
          child: const Center(
            child: Icon(Icons.person, size: 68, color: Color(0xFF111111)),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111111),
                  height: 1.15,
                ),
              ),
              if (username.isNotEmpty)
                Text(
                  '@$username',
                  style: GoogleFonts.poppins(
                      fontSize: 12, color: AppColors.muted),
                ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.amber.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  peran,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                email,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF111111),
                ),
              ),
            ],
          ),
        ),
      ],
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
    final warna =
        isDestructive ? const Color(0xFFE5322D) : const Color(0xFF111111);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDestructive
            ? const Color(0xFFE5322D).withValues(alpha: 0.1)
            : const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, size: 24, color: warna),
        title: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: warna,
          ),
        ),
        trailing: isDestructive
            ? null
            : const Icon(Icons.chevron_right,
                color: Color(0xFF111111), size: 22),
        onTap: onTap,
      ),
    );
  }
}