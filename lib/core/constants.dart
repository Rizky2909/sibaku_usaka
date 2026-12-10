/// Nama koleksi Firestore.
class Koleksi {
  Koleksi._();
  static const users = 'users';
  static const usernames = 'usernames';
  static const bahan = 'bahan_baku';
  static const produksi = 'produksi';
  static const detailProduksi = 'detail_produksi';
  static const riwayat = 'riwayat_stok';
  static const resep = 'resep';
}

class AppConfig {
  AppConfig._();

  static const namaApp = 'SIBAKU USAKA';
  static const subjudul = 'Sistem Bahan Baku Usaha Eka';

  /// Bahan dianggap "hampir kedaluwarsa" bila sisa hari <= nilai ini.
  static const hariPeringatanKedaluwarsa = 7;

  static const satuanList = <String>[
    'kg',
    'gram',
    'liter',
    'ml',
    'butir',
    'pcs',
    'bungkus',
    'sachet',
    'kaleng',
  ];
}
