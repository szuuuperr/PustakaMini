import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

/// Status autentikasi aplikasi.
enum AuthStatus { unknown, authenticated, unauthenticated }

/// Menjembatani Firebase Authentication dengan UI dan menyimpan profil
/// pengguna di Firestore (`users/{uid}`).
///
/// `Firebase.initializeApp()` harus sudah dipanggil sebelum provider ini
/// dibuat.
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? authService, FirestoreService? firestore})
    : _authService = authService ?? AuthService(),
      _firestore = firestore ?? FirestoreService() {
    _authSubscription = _authService.authStateChanges().listen(
      _handleAuthState,
    );
  }

  final AuthService _authService;
  final FirestoreService _firestore;

  StreamSubscription<User?>? _authSubscription;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _handleAuthState(User? firebaseUser) async {
    if (firebaseUser == null) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      _notifySafely();
      return;
    }

    _status = AuthStatus.authenticated;
    _notifySafely();

    try {
      final profile = await _firestore.fetchProfile(firebaseUser.uid);
      if (_disposed) return;

      if (profile != null) {
        _user = profile;
      } else {
        final fallback = _profileFromFirebase(firebaseUser);
        _user = fallback;
        _notifySafely();
        // Buat dokumen profil untuk akun lama yang belum punya dokumen.
        await _firestore.saveProfile(fallback);
        return;
      }
      _notifySafely();
    } catch (_) {
      if (_disposed) return;
      _user = _profileFromFirebase(firebaseUser);
      _notifySafely();
    }
  }

  /// Masuk dengan email dan kata sandi. Mengembalikan `true` bila berhasil.
  Future<bool> signIn(String email, String password) async {
    _error = null;
    _isLoading = true;
    _notifySafely();

    try {
      await _authService.signIn(email: email, password: password);
      return true;
    } catch (error) {
      _error = authErrorMessage(error);
      return false;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  /// Membuat akun baru beserta profil Firestore.
  Future<bool> register(String name, String email, String password) async {
    _error = null;
    _isLoading = true;
    _notifySafely();

    try {
      final firebaseUser = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      final profile = AppUser(
        uid: firebaseUser.uid,
        name: name.trim(),
        email: email.trim(),
        createdAt: DateTime.now(),
      );

      try {
        await _firestore.saveProfile(profile);
      } catch (_) {
        // Akun tetap berhasil dibuat; profil akan disinkronkan saat online.
      }

      _user = profile;
      _status = AuthStatus.authenticated;
      return true;
    } catch (error) {
      _error = authErrorMessage(error);
      return false;
    } finally {
      _isLoading = false;
      _notifySafely();
    }
  }

  /// Keluar dari akun aktif. Status diperbarui lewat stream Firebase.
  Future<void> signOut() async {
    _error = null;
    try {
      await _authService.signOut();
    } catch (error) {
      _error = authErrorMessage(error);
      _notifySafely();
    }
  }

  /// Menghapus pesan error yang sedang ditampilkan.
  void clearError() {
    if (_error == null) return;
    _error = null;
    _notifySafely();
  }

  AppUser _profileFromFirebase(User firebaseUser) {
    final displayName = firebaseUser.displayName?.trim();
    return AppUser(
      uid: firebaseUser.uid,
      name: displayName == null || displayName.isEmpty
          ? 'Pengguna'
          : displayName,
      email: firebaseUser.email ?? '',
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_authSubscription?.cancel());
    _authSubscription = null;
    super.dispose();
  }
}
