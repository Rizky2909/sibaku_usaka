import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/utils.dart';

double _num(dynamic v) => (v is num) ? v.toDouble() : 0;

class ResepBahan {
  final String bahanId;
  final String namaBahan;
  final String satuan;
  final double takaran; // per 1 resep, dalam satuan bahan

  const ResepBahan({
    required this.bahanId,
    required this.namaBahan,
    required this.satuan,
    required this.takaran,
  });

  factory ResepBahan.fromMap(Map<String, dynamic> m) => ResepBahan(
        bahanId: (m['bahanId'] ?? '') as String,
        namaBahan: (m['namaBahan'] ?? '') as String,
        satuan: (m['satuan'] ?? '') as String,
        takaran: _num(m['takaran']),
      );

  Map<String, dynamic> toMap() => {
        'bahanId': bahanId,
        'namaBahan': namaBahan,
        'satuan': satuan,
        'takaran': takaran,
      };
}

class Resep {
  final String id;
  final String nama; // contoh: Bolu Pandan
  final double hasil; // hasil per 1 resep, contoh: 2
  final String satuanHasil; // contoh: loyang
  final List<ResepBahan> bahan;

  const Resep({
    required this.id,
    required this.nama,
    required this.hasil,
    required this.satuanHasil,
    required this.bahan,
  });

  /// Kebutuhan satu bahan untuk [jumlah] (dalam satuan hasil, mis. loyang).
  double perlu(ResepBahan b, double jumlah) =>
      bulat6(b.takaran * jumlah / hasil);

  factory Resep.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final hasil = _num(m['hasil']);
    final list = (m['bahan'] as List?) ?? const [];
    return Resep(
      id: d.id,
      nama: (m['nama'] ?? '') as String,
      hasil: hasil <= 0 ? 1 : hasil,
      satuanHasil: (m['satuanHasil'] ?? '') as String,
      bahan: list
          .map((e) => ResepBahan.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama.trim(),
        'hasil': hasil,
        'satuanHasil': satuanHasil.trim(),
        'bahan': bahan.map((b) => b.toMap()).toList(),
      };
}