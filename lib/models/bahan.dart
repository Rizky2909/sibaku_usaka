import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/utils.dart';

enum StatusBahan { aman, menipis, hampirKedaluwarsa, kedaluwarsa, kosong }

extension StatusBahanX on StatusBahan {
  String get label {
    switch (this) {
      case StatusBahan.aman:
        return 'Aman';
      case StatusBahan.menipis:
        return 'Menipis';
      case StatusBahan.hampirKedaluwarsa:
        return 'Hampir kedaluwarsa';
      case StatusBahan.kedaluwarsa:
        return 'Kedaluwarsa';
      case StatusBahan.kosong:
        return 'Kosong';
    }
  }

  Color get warna {
    switch (this) {
      case StatusBahan.aman:
        return AppColors.aman;
      case StatusBahan.menipis:
        return AppColors.menipis;
      case StatusBahan.hampirKedaluwarsa:
        return AppColors.hampir;
      case StatusBahan.kedaluwarsa:
        return AppColors.kedaluwarsa;
      case StatusBahan.kosong:
        return AppColors.muted;
    }
  }
}

double _num(dynamic v) => (v is num) ? v.toDouble() : 0;
DateTime? _tgl(dynamic v) => v is Timestamp ? v.toDate() : null;

class Bahan {
  final String id;
  final String nama;
  final double stok;
  final String satuan;
  final double stokMinimum;
  final DateTime? tanggalKadaluarsa;
  final double hargaSatuan;
  final String keterangan;
  final String dibuatOleh;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Bahan({
    required this.id,
    required this.nama,
    required this.stok,
    required this.satuan,
    this.stokMinimum = 0,
    this.tanggalKadaluarsa,
    this.hargaSatuan = 0,
    this.keterangan = '',
    this.dibuatOleh = '',
    this.createdAt,
    this.updatedAt,
  });

  /// Sisa hari sampai kedaluwarsa (negatif bila sudah lewat). Null bila tanpa tanggal.
  int? get sisaHari => tanggalKadaluarsa == null
      ? null
      : hanyaTanggal(tanggalKadaluarsa!)
          .difference(hanyaTanggal(DateTime.now()))
          .inDays;

  StatusBahan get status {
    if (stok <= 0) return StatusBahan.kosong;
    final s = sisaHari;
    if (s != null && s < 0) return StatusBahan.kedaluwarsa;
    if (s != null && s <= AppConfig.hariPeringatanKedaluwarsa) {
      return StatusBahan.hampirKedaluwarsa;
    }
    if (stok <= stokMinimum) return StatusBahan.menipis;
    return StatusBahan.aman;
  }

  factory Bahan.fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data() ?? {};
    return Bahan(
      id: d.id,
      nama: (m['nama'] ?? '') as String,
      stok: _num(m['stok']),
      satuan: (m['satuan'] ?? '') as String,
      stokMinimum: _num(m['stokMinimum']),
      tanggalKadaluarsa: _tgl(m['tanggalKadaluarsa']),
      hargaSatuan: _num(m['hargaSatuan']),
      keterangan: (m['keterangan'] ?? '') as String,
      dibuatOleh: (m['dibuatOleh'] ?? '') as String,
      createdAt: _tgl(m['createdAt']),
      updatedAt: _tgl(m['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'nama': nama.trim(),
        'stok': stok,
        'satuan': satuan,
        'stokMinimum': stokMinimum,
        'tanggalKadaluarsa': tanggalKadaluarsa == null
            ? null
            : Timestamp.fromDate(tanggalKadaluarsa!),
        'hargaSatuan': hargaSatuan,
        'keterangan': keterangan.trim(),
      };
}