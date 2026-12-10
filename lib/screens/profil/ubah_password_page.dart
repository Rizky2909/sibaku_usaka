import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../providers/auth_provider.dart';

class UbahPasswordPage extends StatefulWidget {
  const UbahPasswordPage({super.key});

  @override
  State<UbahPasswordPage> createState() => _UbahPasswordPageState();
}

class _UbahPasswordPageState extends State<UbahPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _lihatLama = false;
  bool _lihatBaru = false;
  bool _lihatKonfirmasi = false;
  bool _sibuk = false;

  @override
  void dispose() {
    _lama.dispose();
    _baru.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _sibuk = true);
    final err = await context.read<AuthProvider>().ubahPassword(
          lama: _lama.text,
          baru: _baru.text,
        );
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, 'Password berhasil diubah');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ubah Password',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _label('Password Lama'),
            _field(
              controller: _lama,
              lihat: _lihatLama,
              onToggle: () => setState(() => _lihatLama = !_lihatLama),
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Password lama wajib diisi' : null,
            ),
            _label('Password Baru'),
            _field(
              controller: _baru,
              lihat: _lihatBaru,
              onToggle: () => setState(() => _lihatBaru = !_lihatBaru),
              validator: (v) {
                if (v == null || v.length < 6) return 'Minimal 6 karakter';
                if (v == _lama.text) {
                  return 'Password baru harus berbeda dari yang lama';
                }
                return null;
              },
            ),
            _label('Konfirmasi Password Baru'),
            _field(
              controller: _konfirmasi,
              lihat: _lihatKonfirmasi,
              onToggle: () =>
                  setState(() => _lihatKonfirmasi = !_lihatKonfirmasi),
              validator: (v) =>
                  v != _baru.text ? 'Konfirmasi tidak sama' : null,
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

  Widget _field({
    required TextEditingController controller,
    required bool lihat,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !lihat,
      validator: validator,
      decoration: InputDecoration(
        suffixIcon: IconButton(
          icon: Icon(lihat ? Icons.visibility : Icons.visibility_off),
          onPressed: onToggle,
        ),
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