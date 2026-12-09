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

  const AppUser({
    required this.uid,
    required this.username,
    required this.nama,
    required this.email,
    required this.peran,
  });

  bool get isAdmin => peran == Peran.admin;

  factory AppUser.fromMap(String uid, Map<String, dynamic> m) => AppUser(
        uid: uid,
        username: (m['username'] ?? '') as String,
        nama: (m['nama'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        peran: (m['peran'] == 'admin') ? Peran.admin : Peran.karyawan,
      );
}
