import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../models/bahan.dart';
import '../models/riwayat_stok.dart';

class BahanProvider extends ChangeNotifier {
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  String? _uid;

  List<Bahan> _bahan = const [];
  bool _memuat = true;
  String? _error;

  List<Bahan> get bahan => _bahan;
  bool get memuat => _memuat;
  String? get error => _error;

  Bahan? bahanById(String id) {
    for (final b in _bahan) {
      if (b.id == id) return b;
    }
    return null;
  }

  int jumlahStatus(StatusBahan s) => _bahan.where((b) => b.status == s).length;

  /// Dipanggil otomatis oleh ProxyProvider setiap kali status login berubah.
  void perbarui(AppUser? user) {
    if (user?.uid == _uid) return;
    _uid = user?.uid;
    _sub?.cancel();
    _sub = null;

    if (user == null) {
      _bahan = const [];
      _memuat = false;
      scheduleMicrotask(notifyListeners);
      return;
    }

    _memuat = true;
    _sub = _db.collection(Koleksi.bahan).snapshots().listen(
      (snap) {
        _bahan = snap.docs.map(Bahan.fromDoc).toList()
          ..sort((a, b) =>
              a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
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
  }

  /// Riwayat satu bahan, terbaru di atas (diurutkan di sisi aplikasi
  /// supaya tidak membutuhkan indeks Firestore).
  Stream<List<RiwayatStok>> riwayatBahan(String bahanId) {
    return _db
        .collection(Koleksi.riwayat)
        .where('bahanId', isEqualTo: bahanId)
        .snapshots()
        .map((s) {
      final list = s.docs.map(RiwayatStok.fromDoc).toList()
        ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
      return list;
    });
  }

    /// Aktivitas stok terbaru dari semua bahan (untuk Dashboard).
  Stream<List<RiwayatStok>> riwayatTerbaru({int limit = 5}) {
    return _db
        .collection(Koleksi.riwayat)
        .orderBy('tanggal', descending: true)
        .limit(limit)
        .snapshots()
        .map((s) => s.docs.map(RiwayatStok.fromDoc).toList());
  }

  /// Mengembalikan null bila sukses, atau pesan error.
  Future<String?> tambah(Bahan data, AppUser oleh) async {
    try {
      final now = DateTime.now();
      final ref = _db.collection(Koleksi.bahan).doc();
      final batch = _db.batch();
      batch.set(ref, {
        ...data.toMap(),
        'dibuatOleh': oleh.nama,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
      if (data.stok > 0) {
        batch.set(
          _db.collection(Koleksi.riwayat).doc(),
          RiwayatStok(
            id: '',
            bahanId: ref.id,
            namaBahan: data.nama.trim(),
            satuan: data.satuan,
            jenis: JenisRiwayat.masuk,
            jumlah: data.stok,
            stokSebelum: 0,
            stokSetelah: data.stok,
            keterangan: 'Stok awal',
            oleh: oleh.nama,
            tanggal: now,
          ).toMap(),
        );
      }
      await batch.commit();
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  /// Mengubah data bahan (kecuali stok; stok lewat [ubahStok]).
  Future<String?> ubah(Bahan data) async {
    try {
      final map = data.toMap()..remove('stok');
      map['updatedAt'] = Timestamp.now();
      await _db.collection(Koleksi.bahan).doc(data.id).update(map);
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  /// masuk: stok + jumlah | keluar: stok - jumlah | koreksi: stok = jumlah.
  Future<String?> ubahStok({
    required String bahanId,
    required JenisRiwayat jenis,
    required double jumlah,
    String keterangan = '',
    required AppUser oleh,
  }) async {
    try {
      await _db.runTransaction((tx) async {
        final ref = _db.collection(Koleksi.bahan).doc(bahanId);
        final snap = await tx.get(ref);
        if (!snap.exists) throw 'Bahan tidak ditemukan.';
        final b = Bahan.fromDoc(snap);

        final double baru;
        switch (jenis) {
          case JenisRiwayat.masuk:
            baru = b.stok + jumlah;
            break;
          case JenisRiwayat.keluar:
            baru = b.stok - jumlah;
            break;
          case JenisRiwayat.koreksi:
            baru = jumlah;
            break;
        }
        if (baru < 0) {
          throw 'Stok tidak cukup (tersisa ${fmtAngka(b.stok)} ${b.satuan}).';
        }

        final now = DateTime.now();
        tx.update(ref, {'stok': baru, 'updatedAt': Timestamp.fromDate(now)});
        tx.set(
          _db.collection(Koleksi.riwayat).doc(),
          RiwayatStok(
            id: '',
            bahanId: bahanId,
            namaBahan: b.nama,
            satuan: b.satuan,
            jenis: jenis,
            jumlah: jenis == JenisRiwayat.koreksi
                ? (baru - b.stok).abs()
                : jumlah,
            stokSebelum: b.stok,
            stokSetelah: baru,
            keterangan: keterangan.trim(),
            oleh: oleh.nama,
            tanggal: now,
          ).toMap(),
        );
      });
      return null;
    } catch (e) {
      return _pesan(e);
    }
  }

  Future<String?> hapus(String bahanId) async {
    try {
      await _db.collection(Koleksi.bahan).doc(bahanId).delete();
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
    _sub?.cancel();
    super.dispose();
  }
}