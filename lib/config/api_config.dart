/// Konfigurasi endpoint dan kunci API opsional.
///
/// Kunci Google Books **tidak disimpan di source code**. Berikan saat build
/// atau run:
///
/// ```bash
/// flutter run --dart-define=GOOGLE_BOOKS_API_KEY=<api-key-anda>
/// ```
///
/// Tanpa kunci, Google Books memakai kuota publik bersama yang mudah habis.
class ApiConfig {
  const ApiConfig._();

  /// API key Google Books dari `--dart-define` (string kosong bila tidak ada).
  static const String googleBooksApiKey = String.fromEnvironment(
    'GOOGLE_BOOKS_API_KEY',
  );

  /// `true` bila aplikasi dijalankan dengan API key Google Books.
  static bool get hasGoogleBooksApiKey => googleBooksApiKey.trim().isNotEmpty;
}
