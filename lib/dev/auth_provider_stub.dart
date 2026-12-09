// SEMENTARA: dihapus saat integrasi; diganti kelas asli Orang 2/3.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'app_user_stub.dart';

/// Status autentikasi sementara.
enum AuthStatus { unknown, authenticated, unauthenticated }

/// Provider autentikasi sementara untuk menguji alur Splash, Masuk, Registrasi, dan Profil.
class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _sessionTimer = Timer(const Duration(milliseconds: 1200), () {
      if (_disposed) return;
      _status = AuthStatus.unauthenticated;
      _notifySafely();
    });
  }

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;
  Timer? _sessionTimer;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      _notifySafely();
    }
  }

  Future<bool> signIn(String email, String password) async {
    _error = null;
    _isLoading = true;
    _notifySafely();

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (_disposed) return false;

    if (password == 'salah') {
      _error = 'Email atau kata sandi salah';
      _isLoading = false;
      _notifySafely();
      return false;
    }

    _user = AppUser(
      uid: 'stub-uid',
      name: 'Pengguna Uji',
      email: email.trim(),
      createdAt: DateTime.now(),
    );
    _status = AuthStatus.authenticated;
    _isLoading = false;
    _notifySafely();
    return true;
  }

  Future<bool> register(String name, String email, String password) async {
    _error = null;
    _isLoading = true;
    _notifySafely();

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (_disposed) return false;

    if (email.trim().toLowerCase() == 'sudah@pakai.com') {
      _error = 'Email sudah dipakai';
      _isLoading = false;
      _notifySafely();
      return false;
    }

    _user = AppUser(
      uid: 'stub-uid',
      name: name.trim(),
      email: email.trim(),
      createdAt: DateTime.now(),
    );
    _status = AuthStatus.authenticated;
    _isLoading = false;
    _notifySafely();
    return true;
  }

  Future<void> signOut() async {
    _user = null;
    _status = AuthStatus.unauthenticated;
    _notifySafely();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionTimer?.cancel();
    super.dispose();
  }
}
