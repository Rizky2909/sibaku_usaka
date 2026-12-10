import 'package:cloud_firestore/cloud_firestore.dart';

enum JenisRiwayat { masuk, keluar, koreksi }

extension JenisRiwayatX on JenisRiwayat {
  String get label {
    switch (this) {
      case JenisRiwayat.masuk:
        return 'Stok masuk';
      case JenisRiwayat.keluar:
        return 'Stok keluar';
      case JenisRiwayat.koreksi:
        return 'Koreksi stok';
    }
  }
}

double _num(dynamic v) => (v is num) ? v.toDouble() : 0;

class RiwayatStok {
  final String id;
  final String bahanId;
  final String namaBahan;
  final String satuan;
  final JenisRiwayat jenis;
  final double jumlah; // selalu positif
  final double stokSebelum;
  final double stokSetelah;
  final String keterangan;
  final String oleh;
  final DateTime tanggal;

  const RiwayatStok({
    required this.id,
    required this.bahanId,
    required this.namaBahan,
    required this.satuan,
    required this.jenis,
    required this.jumlah,
    required this.stokSebelum,
    required this.stokSetelah,
    required this.keterangan,
    required this.oleh,
    required this.tanggal,
  });

  bool get bertambah => stokSetelah >= stokSebelum;

  factory RiwayatStok.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    final t = m['tanggal'];
    return RiwayatStok(
      id: d.id,
      bahanId: (m['bahanId'] ?? '') as String,
      namaBahan: (m['namaBahan'] ?? '') as String,
      satuan: (m['satuan'] ?? '') as String,
      jenis: JenisRiwayat.values.firstWhere(
        (e) => e.name == m['jenis'],
        orElse: () => JenisRiwayat.koreksi,
      ),
      jumlah: _num(m['jumlah']),
      stokSebelum: _num(m['stokSebelum']),
      stokSetelah: _num(m['stokSetelah']),
      keterangan: (m['keterangan'] ?? '') as String,
      oleh: (m['oleh'] ?? '') as String,
      tanggal: t is Timestamp ? t.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'bahanId': bahanId,
        'namaBahan': namaBahan,
        'satuan': satuan,
        'jenis': jenis.name,
        'jumlah': jumlah,
        'stokSebelum': stokSebelum,
        'stokSetelah': stokSetelah,
        'keterangan': keterangan,
        'oleh': oleh,
        'tanggal': Timestamp.fromDate(tanggal),
      };
}