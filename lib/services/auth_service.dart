import 'package:firebase_auth/firebase_auth.dart';

/// Pembungkus tipis Firebase Authentication.
///
/// Seluruh akses FirebaseAuth dari aplikasi melewati kelas ini agar provider
/// tetap mudah diuji (inject `FirebaseAuth` palsu bila perlu).
///
/// Pastikan `Firebase.initializeApp()` sudah dipanggil sebelum instance kelas
/// ini dibuat (lihat integrasi di `lib/main.dart`).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  /// Stream status masuk/keluar beserta data pengguna Firebase.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Masuk dengan email dan kata sandi.
  ///
  /// Melempar [FirebaseAuthException] yang dapat diterjemahkan lewat
  /// [authErrorMessage].
  Future<User> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _requireUser(credential);
  }

  /// Membuat akun baru sekaligus menyetel nama tampilan.
  ///
  /// Profil aplikasi (`users/{uid}` di Firestore) disimpan terpisah oleh
  /// pemanggil (provider) melalui `FirestoreService.saveProfile`.
  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = _requireUser(credential);

    final trimmedName = name.trim();
    if (trimmedName.isNotEmpty) {
      await user.updateDisplayName(trimmedName);
      await user.reload();
    }
    return _auth.currentUser ?? user;
  }

  /// Keluar dari akun aktif.
  Future<void> signOut() => _auth.signOut();

  /// Memperbarui nama tampilan akun Firebase.
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.updateDisplayName(name.trim());
    await user.reload();
  }

  User _requireUser(UserCredential credential) {
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase tidak mengembalikan data pengguna.');
    }
    return user;
  }
}

/// Menerjemahkan error autentikasi menjadi pesan Bahasa Indonesia yang jelas.
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah dipakai.';
      case 'weak-password':
        return 'Kata sandi minimal 6 karakter.';
      case 'network-request-failed':
        return 'Gagal terhubung. Periksa koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'operation-not-allowed':
        return 'Metode masuk email belum diaktifkan di Firebase.';
      case 'requires-recent-login':
        return 'Sesi kedaluwarsa. Silakan masuk ulang.';
      default:
        return 'Terjadi kesalahan autentikasi. Coba lagi.';
    }
  }
  return 'Terjadi kesalahan. Coba lagi.';
}
