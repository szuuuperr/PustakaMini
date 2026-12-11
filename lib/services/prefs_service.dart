import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan pengaturan ringan (tema dan tampilan katalog) di
/// SharedPreferences.
///
/// Panggil [init] sekali saat aplikasi mulai, sebelum provider dibuat.
class PrefsService {
  PrefsService._();

  /// Instance bersama agar hasil [init] dapat dipakai seluruh provider.
  static final PrefsService _singleton = PrefsService._();

  factory PrefsService() => _singleton;

  static const String _isDarkModeKey = 'isDarkMode';
  static const String _catalogViewKey = 'catalogView';

  static const String catalogGrid = 'grid';
  static const String catalogList = 'list';

  SharedPreferences? _prefs;

  /// Memuat instance SharedPreferences. Aman dipanggil berulang.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _instance {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('PrefsService.init() harus dipanggil lebih dulu.');
    }
    return prefs;
  }

  bool get isDarkMode => _instance.getBool(_isDarkModeKey) ?? false;

  /// `grid` atau `list`; nilai tak dikenal dianggap `list`.
  String get catalogView {
    final value = _instance.getString(_catalogViewKey);
    return value == catalogGrid ? catalogGrid : catalogList;
  }

  Future<void> setDarkMode(bool value) =>
      _instance.setBool(_isDarkModeKey, value);

  Future<void> setCatalogView(String value) {
    final normalized = value == catalogGrid ? catalogGrid : catalogList;
    return _instance.setString(_catalogViewKey, normalized);
  }

  /// Menghapus semua pengaturan (mis. saat reset pengujian).
  Future<void> clear() => _instance.clear();
}
