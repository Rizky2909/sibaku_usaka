import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _alamat = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _sembunyi1 = true;
  bool _sembunyi2 = true;
  String? _error;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _alamat.dispose();
    _username.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _error = null);
    final auth = context.read<AuthProvider>();
    final err = await auth.daftar(
      username: _username.text.trim(),
      nama: _nama.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      peran: Peran.karyawan,
    );
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sibuk = context.watch<AuthProvider>().sibuk;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BackArrowReg(),
                    const Spacer(),
                    const LogoMini(),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Daftar Akun',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel(text: 'Nama Lengkap'),
                      const SizedBox(height: 4),
                      _InputField(
                        controller: _nama,
                        hint: 'kelompok 2',
                        icon: const Icon(Icons.person_outline, size: 20),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Nama wajib diisi'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(text: 'Email'),
                      const SizedBox(height: 4),
                      _InputField(
                        controller: _email,
                        hint: 'kelompok@gmail.com',
                        icon: const Icon(Icons.email_outlined, size: 20),
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return 'Email wajib diisi';
                          if (!RegExp(
                                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                              ).hasMatch(s)) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(text: 'Alamat'),
                      const SizedBox(height: 4),
                      _InputField(
                        controller: _alamat,
                        hint: 'seiba koto tangah',
                        icon: const Icon(Icons.location_on_outlined, size: 20),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Alamat wajib diisi'
                                : null,
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(text: 'Username'),
                      const SizedBox(height: 4),
                      _InputField(
                        controller: _username,
                        hint: 'klp2',
                        icon: const Icon(Icons.alternate_email, size: 20),
                        validator: (v) {
                          final s = v?.trim() ?? '';
                          if (s.isEmpty) return 'Username wajib diisi';
                          if (!RegExp(r'^[A-Za-z0-9_.]{3,20}$').hasMatch(s)) {
                            return '3-20 karakter: huruf, angka, titik, garis bawah';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(text: 'Password'),
                      const SizedBox(height: 4),
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          _InputField(
                            controller: _password,
                            hint: '••••••••',
                            obscureText: _sembunyi1,
                            icon: const Icon(Icons.lock_outline, size: 20),
                            validator: (v) =>
                                (v == null || v.length < 6)
                                    ? 'Password minimal 6 karakter'
                                    : null,
                          ),
                          Positioned(
                            right: 12,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                _sembunyi1
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                                color: AppColors.muted,
                              ),
                              onPressed: () =>
                                  setState(() => _sembunyi1 = !_sembunyi1),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _FieldLabel(text: 'Konfirmasi Password'),
                      const SizedBox(height: 4),
                      Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          _InputField(
                            controller: _konfirmasi,
                            hint: '••••••••',
                            obscureText: _sembunyi2,
                            icon: const Icon(Icons.lock_reset, size: 20),
                            validator: (v) =>
                                v != _password.text
                                    ? 'Password tidak sama'
                                    : null,
                          ),
                          Positioned(
                            right: 12,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: Icon(
                                _sembunyi2
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                                color: AppColors.muted,
                              ),
                              onPressed: () =>
                                  setState(() => _sembunyi2 = !_sembunyi2),
                            ),
                          ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: Colors.red.shade700,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Colors.red.shade800,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: FilledButton(
                          onPressed: sibuk ? null : _daftar,
                          child: sibuk
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('daftar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BackArrowReg extends StatelessWidget {
  const BackArrowReg({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: const Icon(
        Icons.arrow_back,
        color: AppColors.text,
        size: 28,
      ),
    );
  }
}

class LogoMini extends StatelessWidget {
  const LogoMini({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.amber,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Center(
        child: Text(
          'SIBAKU',
          style: TextStyle(
            color: AppColors.brown,
            fontWeight: FontWeight.w800,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Color(0xFF666666),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Icon icon;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 13, color: AppColors.text),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 13,
          color: Color(0xFF999999),
        ),
        prefixIcon: icon,
        prefixIconConstraints: const BoxConstraints(minWidth: 40),
      ),
    );
  }
}
