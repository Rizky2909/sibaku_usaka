import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../providers/auth_provider.dart';

class InformasiAkunPage extends StatefulWidget {
  const InformasiAkunPage({super.key});

  @override
  State<InformasiAkunPage> createState() => _InformasiAkunPageState();
}

class _InformasiAkunPageState extends State<InformasiAkunPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _alamat;
  bool _sibuk = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user;
    _nama = TextEditingController(text: u?.nama ?? '');
    _alamat = TextEditingController(text: u?.alamat ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    final err = await context.read<AuthProvider>().perbaruiProfil(
      nama: _nama.text,
      alamat: _alamat.text,
    );
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, 'Profil diperbarui');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Informasi Akun',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            color: AppColors.brown,
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _label('Nama Lengkap'),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            _label('Alamat'),
            TextFormField(controller: _alamat, maxLines: 2),
            _label('Username'),
            TextFormField(initialValue: user?.username ?? '', enabled: false),
            _label('Email'),
            TextFormField(initialValue: user?.email ?? '', enabled: false),
            _label('Peran'),
            TextFormField(initialValue: user?.peran.name ?? '', enabled: false),
            const SizedBox(height: 6),
            const Text(
              'Username, email, dan peran tidak dapat diubah dari sini.',
              style: TextStyle(fontSize: 11, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sibuk ? null : _simpan,
              child: _sibuk
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.brown,
      ),
    ),
  );
}
