import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Login pemadam & pemda lewat Firebase Authentication.
/// Akun dibuat developer di Firebase Console; peran disimpan di Firestore
/// (users/{uid} -> role: 'firefighter' | 'government'). Tidak ada fitur daftar di aplikasi.
class AuthService {
  static String _roleName(UserRole r) => r == UserRole.government ? 'government' : 'firefighter';
  static String _roleLabel(UserRole r) => r == UserRole.government ? 'Pemerintah Daerah' : 'Pemadam Kebakaran';

  static Future<void> signIn({required String email, required String password, required UserRole role}) async {
    try {
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.trim(), password: password);
      final doc = await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).get();
      final data = doc.data();
      if (!doc.exists || data?['role'] != _roleName(role) || data?['active'] == false) {
        await FirebaseAuth.instance.signOut();
        throw AuthException('Akun ini tidak terdaftar sebagai ${_roleLabel(role)}.');
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(_message(e.code));
    } on FirebaseException catch (e) {
      await FirebaseAuth.instance.signOut();
      throw AuthException('Gagal memeriksa peran akun (${e.code}).');
    }
  }

  /// Kirim tautan reset kata sandi ke email terdaftar. Tidak memberi tahu apakah email ada.
  static Future<void> sendReset(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return;
      throw AuthException(_message(e.code));
    }
  }

  static Future<void> signOut() => FirebaseAuth.instance.signOut();

  static String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Format email tidak valid';
      case 'user-disabled':
        return 'Akun dinonaktifkan. Hubungi administrator.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet';
      default:
        return 'Gagal masuk ($code)';
    }
  }
}
