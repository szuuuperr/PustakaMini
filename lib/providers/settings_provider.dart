import 'dart:async';

import 'package:flutter/material.dart';

import '../services/prefs_service.dart';

/// Pilihan tampilan katalog.
enum CatalogView { grid, list }

/// Pengaturan tema dan tampilan katalog yang dipersistensikan lewat
/// [PrefsService].
///
/// [PrefsService.init] harus selesai dipanggil sebelum provider ini dibuat.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({PrefsService? prefs}) : _prefs = prefs ?? PrefsService() {
    _isDarkMode = _prefs.isDarkMode;
    _catalogView = _prefs.catalogView == PrefsService.catalogGrid
        ? CatalogView.grid
        : CatalogView.list;
  }

  final PrefsService _prefs;

  late bool _isDarkMode;
  late CatalogView _catalogView;

  bool get isDarkMode => _isDarkMode;
  CatalogView get catalogView => _catalogView;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    unawaited(_prefs.setDarkMode(value));
  }

  void setCatalogView(CatalogView value) {
    if (_catalogView == value) return;
    _catalogView = value;
    notifyListeners();
    unawaited(
      _prefs.setCatalogView(
        value == CatalogView.grid
            ? PrefsService.catalogGrid
            : PrefsService.catalogList,
      ),
    );
  }
}
