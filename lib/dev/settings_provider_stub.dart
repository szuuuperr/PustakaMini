// SEMENTARA: dihapus saat integrasi; diganti kelas asli Orang 2/3.

import 'package:flutter/material.dart';

/// Mode tampilan katalog sementara.
enum CatalogView { grid, list }

/// Provider pengaturan tema dan tampilan katalog di memori (tidak disimpan permanen).
class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  CatalogView _catalogView = CatalogView.list;

  bool get isDarkMode => _isDarkMode;
  CatalogView get catalogView => _catalogView;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setCatalogView(CatalogView value) {
    if (_catalogView == value) return;
    _catalogView = value;
    notifyListeners();
  }
}
