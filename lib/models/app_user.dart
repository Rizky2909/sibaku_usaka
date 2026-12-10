enum Peran { admin, karyawan }

extension PeranX on Peran {
  String get label => this == Peran.admin ? 'Admin/Pemilik' : 'Karyawan';
}

class AppUser {
  final String uid;
  final String username;
  final String nama;
  final String email;
  final Peran peran;
  final String alamat;

  const AppUser({
    required this.uid,
    required this.username,
    required this.nama,
    required this.email,
    required this.peran,
    this.alamat = '',
  });

  bool get isAdmin => peran == Peran.admin;

  AppUser copyWith({String? nama, String? alamat}) => AppUser(
        uid: uid,
        username: username,
        nama: nama ?? this.nama,
        email: email,
        peran: peran,
        alamat: alamat ?? this.alamat,
      );

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        username: (m['username'] ?? '') as String,
        nama: (m['nama'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        peran: (m['peran'] == 'admin') ? Peran.admin : Peran.karyawan,
        alamat: (m['alamat'] ?? '') as String,
      );
}