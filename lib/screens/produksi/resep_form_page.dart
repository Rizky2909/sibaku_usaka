import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/resep.dart';
import '../../providers/bahan_provider.dart';
import '../../providers/produksi_provider.dart';

class _Baris {
  String? bahanId;
  final TextEditingController takaran;
  _Baris({this.bahanId, String teks = ''})
      : takaran = TextEditingController(text: teks);
}

class ResepFormPage extends StatefulWidget {
  final Resep? resep;
  const ResepFormPage({super.key, this.resep});

  @override
  State<ResepFormPage> createState() => _ResepFormPageState();
}

class _ResepFormPageState extends State<ResepFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _hasil;
  late final TextEditingController _satuanHasil;
  final List<_Baris> _baris = [];
  bool _sibuk = false;

  bool get _edit => widget.resep != null;

  @override
  void initState() {
    super.initState();
    final r = widget.resep;
    _nama = TextEditingController(text: r?.nama ?? '');
    _hasil = TextEditingController(text: r == null ? '2' : fmtInput(r.hasil));
    _satuanHasil = TextEditingController(text: r?.satuanHasil ?? 'loyang');
    if (r != null) {
      for (final b in r.bahan) {
        _baris.add(_Baris(bahanId: b.bahanId, teks: fmtInput(b.takaran)));
      }
    } else {
      _baris.add(_Baris());
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _hasil.dispose();
    _satuanHasil.dispose();
    for (final b in _baris) {
      b.takaran.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    if (_baris.isEmpty) {
      showSnack(context, 'Tambahkan minimal satu bahan', error: true);
      return;
    }
    final bahanProv = context.read<BahanProvider>();
    final prov = context.read<ProduksiProvider>();

    final list = <ResepBahan>[];
    for (final b in _baris) {
      final bahan = b.bahanId == null ? null : bahanProv.bahanById(b.bahanId!);
      final t = parseAngka(b.takaran.text);
      if (bahan == null || t == null || t <= 0) {
        showSnack(context, 'Lengkapi semua baris bahan (takaran > 0)',
            error: true);
        return;
      }
      list.add(ResepBahan(
        bahanId: bahan.id,
        namaBahan: bahan.nama,
        satuan: bahan.satuan,
        takaran: t,
      ));
    }

    final resep = Resep(
      id: widget.resep?.id ?? '',
      nama: _nama.text,
      hasil: parseAngka(_hasil.text) ?? 1,
      satuanHasil: _satuanHasil.text,
      bahan: list,
    );

    setState(() => _sibuk = true);
    final err = await prov.simpanResep(resep);
    if (!mounted) return;
    setState(() => _sibuk = false);
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, _edit ? 'Resep diperbarui' : 'Resep ditambahkan');
    Navigator.pop(context);
  }

  Future<void> _hapus() async {
    final ya = await konfirmasi(
      context,
      judul: 'Hapus resep?',
      isi: '"${widget.resep!.nama}" akan dihapus. Riwayat produksi tetap tersimpan.',
      ya: 'Hapus',
      bahaya: true,
    );
    if (!ya || !mounted) return;
    final err =
        await context.read<ProduksiProvider>().hapusResep(widget.resep!.id);
    if (!mounted) return;
    if (err != null) {
      showSnack(context, err, error: true);
      return;
    }
    showSnack(context, 'Resep dihapus');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bahanProv = context.watch<BahanProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_edit ? 'Edit Resep' : 'Tambah Resep',
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700, color: AppColors.brown)),
        actions: [
          if (_edit)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: _hapus,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _label('Nama Produk / Rasa'),
            TextFormField(
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Contoh: Bolu Pandan'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            _label('Hasil satu resep'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _hasil,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: 'Contoh: 2'),
                    validator: (v) {
                      final n = parseAngka(v ?? '');
                      return (n == null || n <= 0) ? 'Isi angka > 0' : null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _satuanHasil,
                    decoration: const InputDecoration(hintText: 'loyang'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Isi satuan'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Bahan dan takaran (per 1 resep)',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (bahanProv.bahan.isEmpty)
              const Text('Belum ada bahan baku. Tambahkan bahan dulu.',
                  style: TextStyle(color: AppColors.muted)),
            for (var i = 0; i < _baris.length; i++) _barisBahan(i, bahanProv),
            TextButton.icon(
              onPressed: () => setState(() => _baris.add(_Baris())),
              icon: const Icon(Icons.add),
              label: const Text('Tambah bahan'),
            ),
            const SizedBox(height: 16),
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

  Widget _barisBahan(int i, BahanProvider bahanProv) {
    final b = _baris[i];
    final dipakaiLain = {
      for (final o in _baris)
        if (!identical(o, b) && o.bahanId != null) o.bahanId!
    };
    final pilihan =
        bahanProv.bahan.where((x) => !dipakaiLain.contains(x.id)).toList();
    final terpilih = b.bahanId == null ? null : bahanProv.bahanById(b.bahanId!);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<String>(
              value: terpilih?.id,
              isExpanded: true,
              hint: const Text('Pilih bahan'),
              items: [
                for (final x in pilihan)
                  DropdownMenuItem(
                    value: x.id,
                    child: Text('${x.nama} (${x.satuan})',
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => b.bahanId = v),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: b.takaran,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'Takaran',
                suffixText: terpilih?.satuan,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Hapus baris',
            icon: const Icon(Icons.close),
            onPressed: () => setState(() {
              b.takaran.dispose();
              _baris.removeAt(i);
            }),
          ),
        ],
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