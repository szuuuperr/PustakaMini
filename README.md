# PustakaMini — Katalog Buku

PustakaMini adalah aplikasi katalog buku pribadi berbasis Flutter untuk mencatat, mencari, dan mengelola koleksi buku secara daring maupun luring. Aplikasi ini merupakan proyek akhir mata kuliah Pengembangan Aplikasi Mobile (TIN6145) dengan target platform Android.

## Anggota

- `[Atmim Nusuki/24051130013]` (Orang 1 — Frontend & UI/UX)
- `[M Yafi Adyatma/24051130024]` (Orang 2 — Backend & Database)
- `[Adela Annur Aziiza/24051130014]` (Orang 3 — Integrasi & Pengujian)

## Cara Menjalankan

1. Pastikan tiga berkas font statis tersedia di `assets/fonts/`:
   - `Fraunces-SemiBold.ttf`
   - `SourceSans3-Regular.ttf`
   - `SourceSans3-SemiBold.ttf`
     _(Unduh keluarga font dari Google Fonts, ambil berkas TTF statis, lalu sesuaikan namanya seperti daftar di atas.)_
2. Konfigurasi Firebase (wajib sekali, sebelum `flutter run`):
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Perintah ini menimpa `lib/firebase_options.dart` dengan konfigurasi proyek Anda dan membuat `android/app/google-services.json`.
   Di Firebase Console, aktifkan **Authentication > Sign-in method > Email/Password** dan buat database **Cloud Firestore**.
3. Terapkan aturan keamanan Firestore dari `firestore.rules` (salin isinya ke Firebase Console > Firestore > Rules, atau `firebase deploy --only firestore:rules`).
4. **API key Google Books (disarankan).** Tanpa key, aplikasi memakai kuota publik bersama yang mudah habis (HTTP 429) sehingga pencarian otomatis dan pindai ISBN gagal. Kuota per proyek Google Cloud jauh lebih lega:
   1. Buka [Google Cloud Console](https://console.cloud.google.com/) pada proyek yang sama dengan Firebase (`pustaka-mini`).
   2. **APIs & Services > Library** → cari **Books API** → **Enable**.
   3. **APIs & Services > Credentials** → **Create credentials > API key**.
   4. Batasi key: **API restrictions** → hanya **Books API**. Jangan memakai pembatasan **Android apps** untuk key ini karena request dari package `http` tidak mengirim header package/SHA-1 sehingga akan ditolak 403.
   5. Jalankan aplikasi dengan key:
      ```bash
      flutter run --dart-define=GOOGLE_BOOKS_API_KEY=<api-key-anda>
      ```
      Untuk VS Code, tambahkan `"args": ["--dart-define=GOOGLE_BOOKS_API_KEY=<api-key-anda>"]` pada `launch.json`. Key tidak disimpan di source code.
5. Jalankan aplikasi dari root proyek:
   ```bash
   flutter pub get
   flutter run --dart-define=GOOGLE_BOOKS_API_KEY=<api-key-anda>
   ```

## Struktur Folder

Tanda `[x]` menunjukkan folder/berkas yang sudah dibuat di repo, sedangkan `[ ]` belum dibuat:

```text
lib/
  [x] main.dart                 # root PustakaApp (MaterialApp, tema, route)
  [x] app/
    [x] routes.dart             # AppRoutes & AppRouter.onGenerateRoute
    [x] theme.dart              # token warna, tema terang & gelap
  [x] firebase_options.dart     # opsi Firebase Android (proyek pustaka-mini)
  [x] config/
    [x] api_config.dart         # API key Google Books dari --dart-define
  [x] core/
    [x] utils/                  # isbn_utils.dart, validators.dart
    [ ] constants.dart
  [x] models/
    [x] book.dart               # Book: fromJson/fromMap/toMap/copyWith
    [x] app_user.dart           # AppUser + profil Firestore
  [x] services/
    [x] auth_service.dart       # FirebaseAuth + pesan error Bahasa Indonesia
    [x] firestore_service.dart  # CRUD users/{uid} & users/{uid}/books
    [x] local_db_service.dart   # sqflite: cache, status synced, tombstone hapus
    [x] prefs_service.dart      # SharedPreferences: isDarkMode, catalogView
    [x] books_api_service.dart  # http -> Google Books (Orang 3)
  [x] repositories/
    [x] book_repository.dart    # gabung Firestore + SQLite (cache/sinkron)
  [x] providers/
    [x] auth_provider.dart      # sesi Firebase + profil Firestore
    [x] book_provider.dart      # katalog, filter, sinkron, Google Books
    [x] settings_provider.dart  # tema & tampilan katalog (persisten)
  [x] screens/
    [x] splash_screen.dart      # cek sesi -> Beranda/Login
    [x] login_screen.dart       # masuk email + sandi
    [x] register_screen.dart    # daftar akun
    [x] home_screen.dart        # katalog list/grid, cari, filter favorit
    [x] add_book_screen.dart    # form manual + cari Google Books + pindai ISBN
    [x] book_detail_screen.dart # detail, toggle, edit, hapus
    [x] edit_book_screen.dart   # ubah data buku
    [x] collection_screen.dart  # tab Favorit & Dipinjam
    [x] profile_screen.dart     # profil, tema, tampilan katalog
    [x] scan_isbn_screen.dart   # kamera mobile_scanner -> pop(isbn)
  [x] widgets/
    [x] book_card.dart  status_chip.dart  app_drawer.dart
    [x] cover_image.dart  empty_state.dart  error_box.dart
    [x] scan_overlay.dart  book_form.dart  app_dialogs.dart  user_avatar.dart
[x] assets/fonts/
[x] firestore.rules             # security rules users/{uid}
[ ] screenshots/
[x] test/                       # unit + widget test
[x] README.md
```

## Tabel Modul → File & Layar

| Modul                        | File / Layar                                                                                                                                                                        |
| ---------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Job 1 — Pengenalan Flutter   | `lib/main.dart`, `README.md`, struktur `lib/`                                                                                                                                       |
| Job 2 — Dasar Dart           | —                                                                                                                                                                                   |
| Job 3 — OOP & Async          | `lib/models/book.dart`, `lib/models/app_user.dart` (class, `fromJson`/`toMap`, `copyWith`), `async/await` + `try-catch` di service/repository                                       |
| Job 4 — Widget               | `lib/main.dart`, layar di `lib/screens/`, widget reusable di `lib/widgets/`                                                                                                         |
| Job 5 — Layout Dasar         | `lib/screens/book_detail_screen.dart`, `lib/widgets/book_card.dart` (Row/Column/Container/Stack/Expanded)                                                                           |
| Job 6 — Responsif & Reusable | `lib/widgets/book_card.dart`, `status_chip.dart`, grid responsif di `home_screen.dart`                                                                                              |
| Job 7 — Sesuai Lab Sheet     | —                                                                                                                                                                                   |
| Job 8 — Navigasi             | `lib/app/routes.dart`, `lib/screens/splash_screen.dart` (navigasi uji sementara)                                                                                                    |
| Job 9 — State Management     | `lib/providers/auth_provider.dart`, `book_provider.dart`, `settings_provider.dart`                                                                                                  |
| Job 10 — Penyimpanan Lokal   | `lib/services/local_db_service.dart` (sqflite), `lib/services/prefs_service.dart` (SharedPreferences)                                                                               |
| Job 11 — Sesuai Lab Sheet    | —                                                                                                                                                                                   |
| Job 12 — Firebase            | `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `lib/providers/auth_provider.dart`, `lib/main.dart`, `lib/firebase_options.dart`, `firestore.rules`        |
| REST API (Google Books)      | `lib/services/books_api_service.dart`, `lib/core/utils/isbn_utils.dart`, `lib/providers/book_provider.dart`, `lib/screens/api_book_list_screen.dart`, `api_book_detail_screen.dart` |

## Sumber Luar

### Font

- **Fraunces** — SIL Open Font License 1.1: https://fonts.google.com/specimen/Fraunces
- **Source Sans 3** — SIL Open Font License 1.1: https://fonts.google.com/specimen/Source+Sans+3

### Paket Dart/Flutter (`pubspec.yaml`)

Saat ini terpasang di `pubspec.yaml`:

- `provider`, `shared_preferences`, `sqflite`, `path`, `http`, `mobile_scanner`
- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `cupertino_icons`, `flutter_lints` (`dev_dependencies`)

Catatan: `lib/firebase_options.dart` sudah diisi untuk proyek Firebase `pustaka-mini` (aplikasi Android `com.example.pustaka_mini`), dan `android/app/google-services.json` sudah tersedia. Bila memakai proyek Firebase lain atau mengganti nama paket, jalankan ulang `flutterfire configure` (lihat langkah menjalankan).

## Catatan API Key

Endpoint dasar Google Books Volumes API (`https://www.googleapis.com/books/v1/volumes`) dapat dipakai tanpa kunci API, tetapi kuota publiknya mudah habis. Apabila kunci API digunakan, berikan lewat `--dart-define=GOOGLE_BOOKS_API_KEY=...`; `lib/config/api_config.dart` membaca nilainya dan kunci tidak pernah di-hardcode di source code.
