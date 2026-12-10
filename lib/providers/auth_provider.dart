import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/app_user.dart';

/// Mengelola login, registrasi, logout, dan profil pengguna yang sedang aktif.
/// Login memakai USERNAME: username dipetakan ke email lewat koleksi `usernames`,
/// lalu Firebase Authentication memverifikasi email + password.
/// Jika Firebase tidak tersedia (belum dikonfigurasi), data disimpan secara lokal
/// lewat SharedPreferences sehingga aplikasi tetap bisa digunakan offline.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _inisialisasi();
  }

  Future<void> _inisialisasi() async {
    _firebaseAktif = false;
    try {
      _sub = _auth.authStateChanges().listen(_onAuthChanged);
      _firebaseAktif = true;
    } catch (_) {
      _firebaseAktif = false;
    }
    await _muatLokal();
    _memuat = false;
    notifyListeners();
  }

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  StreamSubscription<User?>? _sub;

  bool _firebaseAktif = false;
  SharedPreferences? _prefs;

  static const _kUsers = 'sibaku_users';
  static const _kCurrent = 'sibaku_current_user';
  static const _kDemoSeeded = 'sibaku_demo_seeded';

  final _demoUsers = <String, Map<String, String>>{
    'admin': {
      'nama': 'Admin Pemilik',
      'email': 'admin@sibaku.id',
      'password': 'admin123',
      'peran': 'admin',
    },
    'karyawan': {
      'nama': 'Karyawan Toko',
      'email': 'karyawan@sibaku.id',
      'password': 'karyawan123',
      'peran': 'karyawan',
    },
  };

  AppUser? _user;
  bool _memuat = true;
  bool _sibuk = false;
  bool _mendaftar = false;

  AppUser? get user => _user;
  bool get memuat => _memuat;
  bool get sibuk => _sibuk;
  bool get isAdmin => _user?.isAdmin ?? false;

  Future<void> _muatLokal() async {
    _prefs = await SharedPreferences.getInstance();
    if (!(_prefs?.getBool(_kDemoSeeded) ?? false)) {
      final users = <String, AppUser>{};
      for (final entry in _demoUsers.entries) {
        users[entry.key] = AppUser(
          uid: 'demo_${entry.key}',
          username: entry.key,
          nama: entry.value['nama']!,
          email: entry.value['email']!,
          peran: entry.value['peran'] == 'admin' ? Peran.admin : Peran.karyawan,
        );
      }
      await _simpanUsersLokal(users);
      await _prefs?.setBool(_kDemoSeeded, true);
    }
    final raw = _prefs?.getString(_kCurrent);
    if (raw != null && raw.isNotEmpty) {
      final users = _bacaUsersLokal();
      _user = users[raw];
    }
  }

  Map<String, AppUser> _bacaUsersLokal() {
    final raw = _prefs?.getString(_kUsers);
    if (raw == null || raw.isEmpty) return {};
    final Map<String, dynamic> map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((key, value) {
      final u = value as Map<String, dynamic>;
      return MapEntry(
        key,
        AppUser(
          uid: u['uid'] ?? key,
          username: key,
          nama: u['nama'] ?? '',
          email: u['email'] ?? '',
          peran: (u['peran'] == 'admin') ? Peran.admin : Peran.karyawan,
          alamat: u['alamat'] ?? '',
        ),
      );
    });
  }

  Future<void> _simpanUsersLokal(Map<String, AppUser> users) async {
    final map = <String, dynamic>{};
    for (final entry in users.entries) {
      map[entry.key] = {
        'uid': entry.value.uid,
        'username': entry.value.username,
        'nama': entry.value.nama,
        'email': entry.value.email,
        'peran': entry.value.peran.name,
        'alamat': entry.value.alamat,
      };
    }
    await _prefs?.setString(_kUsers, jsonEncode(map));
  }

  Future<void> _simpanPasswordLokal(String username, String password) async {
    await _prefs?.setString('$_kUsers/${username}_pw', password);
  }

  Future<void> _setCurrentLokal(String? username) async {
    await _prefs?.setString(_kCurrent, username ?? '');
    _user = username == null ? null : _bacaUsersLokal()[username];
  }

  Future<void> _onAuthChanged(User? u) async {
    if (_mendaftar) return;
    if (u == null) {
      _user = null;
      _memuat = false;
      notifyListeners();
      return;
    }
    _memuat = true;
    notifyListeners();
    try {
      final doc = await _db.collection(Koleksi.users).doc(u.uid).get();
      if (doc.exists) {
        _user = AppUser.fromMap(u.uid, doc.data()!);
      } else {
        await _auth.signOut();
        _user = null;
      }
    } catch (_) {
      _user = null;
    }
    _memuat = false;
    notifyListeners();
  }

  Future<String?> login(String username, String password) async {
    _sibuk = true;
    notifyListeners();
    try {
      if (_firebaseAktif) {
        final uname = username.trim().toLowerCase();
        final snap = await _db.collection(Koleksi.usernames).doc(uname).get();
        if (!snap.exists) return 'Username atau password salah.';
        final email = snap.data()!['email'] as String;
        await _auth.signInWithEmailAndPassword(
            email: email, password: password);
        return null;
      }

      final users = _bacaUsersLokal();
      final uname = username.trim().toLowerCase();
      final entry = users[uname];
      if (entry == null) return 'Username atau password salah.';
      final demo = _demoUsers[uname];
      final storedPw = demo != null
          ? demo['password']
          : _prefs?.getString('$_kUsers/${uname}_pw');
      if (storedPw == null || storedPw != password) {
        return 'Username atau password salah.';
      }
      await _setCurrentLokal(uname);
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanAuth(e);
    } catch (_) {
      return 'Terjadi kesalahan. Periksa koneksi internet Anda.';
    } finally {
      _sibuk = false;
      notifyListeners();
    }
  }

  Future<String?> daftar({
    required String username,
    required String nama,
    required String email,
    required String password,
    required Peran peran,
    String alamat = '',
  }) async {
    final uname = username.trim().toLowerCase();
    final emailBersih = email.trim();

    _sibuk = true;
    _mendaftar = true;
    notifyListeners();
    User? baru;
    try {
      if (_firebaseAktif) {
        final cek = await _db.collection(Koleksi.usernames).doc(uname).get();
        if (cek.exists) return 'Username sudah dipakai, pilih yang lain.';

        final cred = await _auth.createUserWithEmailAndPassword(
          email: emailBersih,
          password: password,
        );
        baru = cred.user!;

        final batch = _db.batch();
        batch.set(_db.collection(Koleksi.users).doc(baru.uid), {
          'username': uname,
          'nama': nama.trim(),
          'email': emailBersih,
          'alamat': alamat.trim(),
          'peran': peran.name,
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.set(_db.collection(Koleksi.usernames).doc(uname), {
          'email': emailBersih,
          'uid': baru.uid,
        });
        await batch.commit();

        _user = AppUser(
          uid: baru.uid,
          username: uname,
          nama: nama.trim(),
          email: emailBersih,
          peran: peran,
          alamat: alamat.trim(),
        );
        _memuat = false;
        return null;
      }

      final users = _bacaUsersLokal();
      if (users.containsKey(uname)) {
        return 'Username sudah dipakai, pilih yang lain.';
      }

      final uid = 'local_${DateTime.now().millisecondsSinceEpoch}';
      users[uname] = AppUser(
        uid: uid,
        username: uname,
        nama: nama.trim(),
        email: emailBersih,
        peran: peran,
        alamat: alamat.trim(),
      );
      await _simpanUsersLokal(users);
      await _simpanPasswordLokal(uname, password);
      await _setCurrentLokal(uname);
      _memuat = false;
      return null;
    } on FirebaseAuthException catch (e) {
      return _pesanAuth(e);
    } catch (_) {
      try {
        await baru?.delete();
      } catch (_) {}
      return 'Gagal membuat akun. Periksa koneksi internet Anda.';
    } finally {
      _mendaftar = false;
      _sibuk = false;
      notifyListeners();
    }
  }

  Future<void> keluar() async {
    try {
      if (_firebaseAktif) {
        await _auth.signOut();
      }
    } catch (_) {}
    await _setCurrentLokal(null);
  }

  /// Mengubah nama dan alamat akun yang sedang login.
  Future<String?> perbaruiProfil({
    required String nama,
    required String alamat,
  }) async {
    final u = _user;
    if (u == null) return 'Sesi berakhir, silakan masuk lagi.';
    if (!_firebaseAktif) {
      return 'Fitur ini membutuhkan koneksi Firebase.';
    }
    try {
      await _db.collection(Koleksi.users).doc(u.uid).update({
        'nama': nama.trim(),
        'alamat': alamat.trim(),
      });
      _user = u.copyWith(nama: nama.trim(), alamat: alamat.trim());
      notifyListeners();
      return null;
    } catch (_) {
      return 'Gagal menyimpan. Periksa koneksi internet Anda.';
    }
  }

  /// Mengganti password setelah memverifikasi password lama.
  Future<String?> ubahPassword({
    required String lama,
    required String baru,
  }) async {
    if (!_firebaseAktif) {
      return 'Fitur ini membutuhkan koneksi Firebase.';
    }
    final fu = _auth.currentUser;
    if (fu == null || fu.email == null) {
      return 'Sesi berakhir, silakan masuk lagi.';
    }
    try {
      final cred = EmailAuthProvider.credential(
        email: fu.email!,
        password: lama,
      );
      await fu.reauthenticateWithCredential(cred);
      await fu.updatePassword(baru);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return 'Password lama salah.';
      }
      return _pesanAuth(e);
    } catch (_) {
      return 'Terjadi kesalahan. Periksa koneksi internet Anda.';
    }
  }

  String _pesanAuth(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Username atau password salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa saat.';
      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}