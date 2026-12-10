import 'package:cloud_firestore/cloud_firestore.dart';

double _num(dynamic v) => (v is num) ? v.toDouble() : 0;

class PemakaianBahan {
  final String bahanId;
  final String namaBahan;
  final String satuan;
  final double jumlah;
  final double hargaSatuan;

  const PemakaianBahan({
    required this.bahanId,
    required this.namaBahan,
    required this.satuan,
    required this.jumlah,
    required this.hargaSatuan,
  });

  factory PemakaianBahan.fromMap(Map<String, dynamic> m) => PemakaianBahan(
        bahanId: (m['bahanId'] ?? '') as String,
        namaBahan: (m['namaBahan'] ?? '') as String,
        satuan: (m['satuan'] ?? '') as String,
        jumlah: _num(m['jumlah']),
        hargaSatuan: _num(m['hargaSatuan']),
      );

  Map<String, dynamic> toMap() => {
        'bahanId': bahanId,
        'namaBahan': namaBahan,
        'satuan': satuan,
        'jumlah': jumlah,
        'hargaSatuan': hargaSatuan,
      };
}

class Produksi {
  final String id;
  final String resepId;
  final String namaProduk;
  final double jumlah;
  final String satuanHasil;
  final DateTime tanggal;
  final String oleh;
  final String olehUid;
  final List<PemakaianBahan> bahan;

  const Produksi({
    required this.id,
    required this.resepId,
    required this.namaProduk,
    required this.jumlah,
    required this.satuanHasil,
    required this.tanggal,
    required this.oleh,
    required this.olehUid,
    required this.bahan,
  });

  factory Produksi.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final t = m['tanggal'];
    final list = (m['bahan'] as List?) ?? const [];
    return Produksi(
      id: d.id,
      resepId: (m['resepId'] ?? '') as String,
      namaProduk: (m['namaProduk'] ?? '') as String,
      jumlah: _num(m['jumlah']),
      satuanHasil: (m['satuanHasil'] ?? '') as String,
      tanggal: t is Timestamp ? t.toDate() : DateTime.now(),
      oleh: (m['oleh'] ?? '') as String,
      olehUid: (m['olehUid'] ?? '') as String,
      bahan: list
          .map((e) =>
              PemakaianBahan.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
        'resepId': resepId,
        'namaProduk': namaProduk,
        'jumlah': jumlah,
        'satuanHasil': satuanHasil,
        'tanggal': Timestamp.fromDate(tanggal),
        'oleh': oleh,
        'olehUid': olehUid,
        'bahan': bahan.map((b) => b.toMap()).toList(),
      };
}