import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/bahan.dart';
import '../../providers/auth_provider.dart';
import '../../providers/bahan_provider.dart';

/// Form tambah (bahan == null) atau edit bahan.
class BahanFormPage extends StatefulWidget {
  final Bahan? bahan;
  const BahanFormPage({super.key, this.bahan});

  @override
  State<BahanFormPage> createState() => _BahanFormPageState();
}

class _BahanFormPageState extends State<BahanFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _stok;
  late final TextEditingController _min;
  late final TextEditingController _harga;
  late final TextEditingController _ket;
  String? _satuan;
  DateTime? _tgl;
  bool _sibuk = false;

  bool get _edit => widget.bahan != null;

  @override
  void initState() {
    super.initState();
    final b = widget.bahan;
    _nama = TextEditingController(text: b?.nama ?? '');
    _stok = TextEditingController(text: b == null ? '' : fmtInput(b.stok));
    _min = TextEditingController(
      text: b == null || b.stokMinimum == 0 ? '' : fmtInput(b.stokMinimum),
    );
    _harga = TextEditingController(
      text: b == null || b.hargaSatuan == 0 ? '' : fmtInput(b.hargaSatuan),
    );
    _ket = TextEditingController(text: b?.keterangan ?? '');
    _satuan = b?.satuan;
    _tgl = b?.tanggalKadaluarsa;
  }

  @override
  void dispose() {
    _nama.dispose();
    _stok.dispose();
    _min.dispose();
    _harga.dispose();
    _ket.dispose();
    super.dispose();
  }

  String? _wajibAngka(String? v) {
    final n = parseAngka(v ?? '');
    if (n == null || n < 0) return 'Masukkan angka yang valid';
    return null;
  }

  String? _opsionalAngka(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    return _wajibAngka(v);
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tgl ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (hasil != null) setState(() => _tgl = hasil);
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user!;
    final prov = context.read<BahanProvider>();

    final data = Bahan(
      id: widget.bahan?.id ?? '',
      nama: _nama.text,
      stok: _edit ? widget.bahan!.stok : (parseAngka(_stok.text) ?? 0),
      satuan: _satuan!,
      stokMinimum: parseAngka(_min.text) ?? 0,
      tanggalKadaluarsa: _tgl,
      hargaSatuan: parseAngka(_harga.text) ?? 0,
      keterangan: _ket.text,
    );

    setState(() => _sibuk = true);
    final err = _edit ? await prov.ubah(data) : await prov.tambah(data, user);
    if (!mounted) return;
    setState(() => _sibuk = false);

    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, _edit ? 'Bahan diperbarui' : 'Bahan ditambahkan');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _edit ? 'Edit Bahan' : 'Tambah Bahan',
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
            _label('Nama Bahan'),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Contoh: Tepung Terigu',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            _label(
              _edit ? 'Jumlah Stok (ubah lewat halaman detail)' : 'Jumlah Stok',
            ),
            TextFormField(
              controller: _stok,
              enabled: !_edit,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                hintText: 'Masukkan Jumlah Stok',
              ),
              validator: _edit ? null : _wajibAngka,
            ),
            _label('Pilih Satuan'),
            DropdownButtonFormField<String>(
              value: _satuan,
              hint: const Text('Pilih satuan'),
              items: [
                for (final s in AppConfig.satuanList)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) => setState(() => _satuan = v),
              validator: (v) => v == null ? 'Pilih satuan' : null,
            ),
            _label('Stok Minimum (batas "Menipis")'),
            TextFormField(
              controller: _min,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(hintText: 'Contoh: 5'),
              validator: _opsionalAngka,
            ),
            _label('Harga Satuan (Rp)'),
            TextFormField(
              controller: _harga,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(hintText: 'Contoh: 12000'),
              validator: _opsionalAngka,
            ),
            _label('Tanggal Kedaluwarsa'),
            InkWell(
              onTap: _pilihTanggal,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  suffixIcon: _tgl == null
                      ? const Icon(Icons.calendar_month_outlined)
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => setState(() => _tgl = null),
                        ),
                ),
                child: Text(
                  _tgl == null ? 'dd/mm/yyyy' : fmtTanggal(_tgl),
                  style: TextStyle(
                    color: _tgl == null ? AppColors.muted : AppColors.text,
                  ),
                ),
              ),
            ),
            _label('Keterangan (Opsional)'),
            TextFormField(
              controller: _ket,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Masukkan Keterangan',
              ),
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
