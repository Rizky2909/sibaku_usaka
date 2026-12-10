import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../models/bahan.dart';
import '../models/produksi.dart';
import '../models/resep.dart';
import '../models/riwayat_stok.dart';

// ---- Data awal sesuai tabel resep Usaha Eka (1 resep = 2 loyang) ----
const _bahanAwal = <(String, String)>[
  ('Tepung terigu', 'kg'),
  ('Gula', 'kg'),
  ('Mentega', 'kg'),
  ('Susu bubuk', 'kg'),
  ('Baking powder', 'kg'),
  ('TBM', 'kg'),
  ('Vanili', 'ml'),
  ('Telur', 'butir'),
  ('Tape', 'kg'),
  ('Pasta pandan', 'ml'),
];

const _dasar = <(String, double)>[
  ('Tepung terigu', 0.5),
  ('Gula', 0.5),
  ('Mentega', 0.15),
  ('Susu bubuk', 0.015),
  ('Baking powder', 0.015),
  ('TBM', 0.015),
  ('Vanili', 20),
  ('Telur', 12),
];

final _resepAwal = <(String, List<(String, double)>)>[
  ('Bolu Original', _dasar),
  ('Bolu Tape', [..._dasar, ('Tape', 0.25)]),
  ('Bolu Pandan', [..._dasar, ('Pasta pandan', 40)]),
];

class ProduksiProvider extends ChangeNotifier {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subResep;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subProduksi;
  String? _uid;

  List<Resep> _resep = const [];
  List<Produksi> _produksi = const [];
  bool _memuat = true;
  String? _error;

  List<Resep> get resep => _resep;
  List<Produksi> get produksi => _produksi;
  bool get memuat => _memuat;
  String? get error => _error;

  Resep? resepById(String? id) {
    if (id == null) return null;
    for (final r in _resep) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Jumlah kegiatan produksi yang dicatat hari ini.
  int get jumlahHariIni {
    final hari = hanyaTanggal(DateTime.now());
    return _produksi.where((p) => hanyaTanggal(p.tanggal) == hari).length;
  }

  void perbarui(AppUser? user) {
    if (user?.uid == _uid) return;
    _uid = user?.uid;
    _subResep?.cancel();
    _subProduksi?.cancel();
    _subResep = null;
    _subProduksi = null;

    if (user == null) {
      _resep = const [];
      _produksi = const [];
      _memuat = false;
      scheduleMicrotask(notifyListeners);
      return;
    }

    _memuat = true;
    _subResep = _db.collection(Koleksi.resep).snapshots().listen(
      (snap) {
        _resep = snap.docs.map(Resep.fromDoc).toList()
          ..sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
        _memuat = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = _pesan(e);
        _memuat = false;
        notifyListeners();
      },
    );
    _subProduksi = _db
        .collection(Koleksi.produksi)
        .orderBy('tanggal', descending: true)
        .limit(50)
        .snapshots()
        .listen(
      (snap) {
        _produksi = snap.docs.map(Produksi.fromDoc).toList();
        notifyListeners();
      },
      onError: (Object e) {
        _error = _pesan(e);
        notifyListeners();
      },
    );
  }

  Future<String?> simpanResep(Resep r) async {
    try {
      final col = _db.collection(Koleksi.resep);
      if (r.id.isEmpty) {
        await col.add(r.toMap());
      } else {
        await col.doc(r.id).set(r.toMap());
      }
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  Future<String?> hapusResep(String id) async {
    try {
      await _db.collection(Koleksi.resep).doc(id).delete();
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  /// Mencatat produksi: cek stok, kurangi stok, simpan produksi dan riwayat
  /// dalam satu transaction. Bila ada bahan kurang, tidak ada yang berubah.
  Future<String?> catatProduksi({
    required Resep resep,
    required double jumlah,
    required AppUser oleh,
  }) async {
    if (jumlah <= 0) return 'Jumlah produksi harus lebih dari 0.';
    if (resep.bahan.isEmpty) return 'Resep ini belum memiliki bahan.';
    try {
      // Gabungkan bila satu bahan muncul lebih dari sekali.
      final perlu = <String, double>{};
      for (final b in resep.bahan) {
        perlu[b.bahanId] = bulat6((perlu[b.bahanId] ?? 0) + resep.perlu(b, jumlah));
      }

      await _db.runTransaction((tx) async {
        final refs = {
          for (final id in perlu.keys) id: _db.collection(Koleksi.bahan).doc(id)
        };

        // Semua pembacaan dulu, baru penulisan.
        final data = <String, Bahan>{};
        final kurang = <String>[];
        for (final e in refs.entries) {
          final snap = await tx.get(e.value);
          if (!snap.exists) {
            kurang.add('Ada bahan dalam resep yang sudah dihapus');
            continue;
          }
          final b = Bahan.fromDoc(snap);
          data[e.key] = b;
          final butuh = perlu[e.key]!;
          if (b.stok + 1e-9 < butuh) {
            kurang.add(
                '${b.nama}: kurang ${fmtAngka(bulat6(butuh - b.stok))} ${b.satuan}');
          }
        }
        if (kurang.isNotEmpty) {
          throw 'Stok bahan tidak mencukupi:\n${kurang.map((e) => '• $e').join('\n')}';
        }

        final now = DateTime.now();
        final pakai = <PemakaianBahan>[];
        for (final id in perlu.keys) {
          final b = data[id]!;
          final jml = perlu[id]!;
          final baru = bulat6(b.stok - jml);
          tx.update(refs[id]!, {
            'stok': baru,
            'updatedAt': Timestamp.fromDate(now),
          });
          tx.set(
            _db.collection(Koleksi.riwayat).doc(),
            RiwayatStok(
              id: '',
              bahanId: id,
              namaBahan: b.nama,
              satuan: b.satuan,
              jenis: JenisRiwayat.keluar,
              jumlah: jml,
              stokSebelum: b.stok,
              stokSetelah: baru,
              keterangan:
                  'Produksi ${resep.nama} (${fmtAngka(jumlah)} ${resep.satuanHasil})',
              oleh: oleh.nama,
              tanggal: now,
            ).toMap(),
          );
          pakai.add(PemakaianBahan(
            bahanId: id,
            namaBahan: b.nama,
            satuan: b.satuan,
            jumlah: jml,
            hargaSatuan: b.hargaSatuan,
          ));
        }

        tx.set(
          _db.collection(Koleksi.produksi).doc(),
          Produksi(
            id: '',
            resepId: resep.id,
            namaProduk: resep.nama,
            jumlah: jumlah,
            satuanHasil: resep.satuanHasil,
            tanggal: now,
            oleh: oleh.nama,
            olehUid: oleh.uid,
            bahan: pakai,
          ).toMap(),
        );
      });
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  /// Membuat bahan (stok 0) dan 3 resep bolu dari tabel owner.
  /// Data yang sudah ada (nama sama) tidak diubah.
  Future<String?> isiDataAwal(AppUser oleh) async {
    try {
      final snapBahan = await _db.collection(Koleksi.bahan).get();
      final idByNama = <String, String>{};
      final satuanAda = <String, String>{};
      for (final d in snapBahan.docs) {
        final k = ((d.data()['nama'] ?? '') as String).trim().toLowerCase();
        idByNama[k] = d.id;
        satuanAda[k] = (d.data()['satuan'] ?? '') as String;
      }
      final snapResep = await _db.collection(Koleksi.resep).get();
      final resepAda = {
        for (final d in snapResep.docs)
          ((d.data()['nama'] ?? '') as String).trim().toLowerCase()
      };
      final satuanAwal = {for (final b in _bahanAwal) b.$1.toLowerCase(): b.$2};

      // Satuan bahan yang sudah ada harus sama dengan satuan di resep.
      for (final e in satuanAwal.entries) {
        final ada = satuanAda[e.key];
        if (ada != null && ada != e.value) {
          return 'Bahan "${e.key}" sudah ada dengan satuan "$ada", '
              'sedangkan resep memakai "${e.value}". Samakan satuannya dulu.';
        }
      }

      final now = DateTime.now();
      final batch = _db.batch();

      for (final (nama, satuan) in _bahanAwal) {
        final k = nama.toLowerCase();
        if (idByNama.containsKey(k)) continue;
        final ref = _db.collection(Koleksi.bahan).doc();
        idByNama[k] = ref.id;
        batch.set(ref, {
          ...Bahan(id: '', nama: nama, stok: 0, satuan: satuan).toMap(),
          'dibuatOleh': oleh.nama,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
        });
      }

      for (final (namaResep, daftar) in _resepAwal) {
        if (resepAda.contains(namaResep.toLowerCase())) continue;
        final resep = Resep(
          id: '',
          nama: namaResep,
          hasil: 2,
          satuanHasil: 'loyang',
          bahan: [
            for (final (nama, takaran) in daftar)
              ResepBahan(
                bahanId: idByNama[nama.toLowerCase()]!,
                namaBahan: nama,
                satuan: satuanAwal[nama.toLowerCase()]!,
                takaran: takaran,
              ),
          ],
        );
        batch.set(_db.collection(Koleksi.resep).doc(), resep.toMap());
      }

      await batch.commit();
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  String _pesan(Object e) {
    if (e is String) return e;
    if (e is FirebaseException) {
      if (e.code == 'permission-denied') {
        return 'Anda tidak punya izin untuk aksi ini.';
      }
      if (e.code == 'unavailable') return 'Tidak ada koneksi ke server.';
      return e.message ?? e.code;
    }
    return 'Terjadi kesalahan: $e';
  }

  @override
  void dispose() {
    _subResep?.cancel();
    _subProduksi?.cancel();
    super.dispose();
  }
}