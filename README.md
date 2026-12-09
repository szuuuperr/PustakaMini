# PustakaMini — Katalog Buku

PustakaMini adalah aplikasi katalog buku pribadi berbasis Flutter untuk mencatat, mencari, dan mengelola koleksi buku secara daring maupun luring. Aplikasi ini merupakan proyek akhir mata kuliah Pengembangan Aplikasi Mobile (TIN6145) dengan target platform Android.

## Anggota

- `[Atmim Nusuki/24051130013]` (Orang 1 — Frontend & UI/UX)
- `[M Yafi/2405113]` (Orang 2 — Backend & Database)
- `[Adela/2405113]` (Orang 3 — Integrasi & Pengujian)

## Cara Menjalankan

1. Pastikan tiga berkas font statis tersedia di `assets/fonts/`:
   - `Fraunces-SemiBold.ttf`
   - `SourceSans3-Regular.ttf`
   - `SourceSans3-SemiBold.ttf`
   *(Unduh keluarga font dari Google Fonts, ambil berkas TTF statis, lalu sesuaikan namanya seperti daftar di atas.)*
2. Jalankan perintah berikut di root proyek:
   ```bash
   flutter pub get
   flutter run
   ```

## Struktur Folder

Tanda `[x]` menunjukkan folder/berkas yang sudah dibuat di repo, sedangkan `[ ]` belum dibuat pada tahap setup ini:

```text
lib/
  [x] main.dart                 # root PustakaApp (MaterialApp, tema, route)
  [x] app/
    [x] routes.dart             # AppRoutes & AppRouter.onGenerateRoute
    [x] theme.dart              # token warna, tema terang & gelap
  [ ] config/
    [ ] api_config.dart         # base URL & (opsional) API key
  [ ] core/
    [ ] utils/                  # fungsi bantu murni (validator, formatter, isbn_utils)
    [ ] constants.dart
  [ ] models/
    [ ] book.dart
    [ ] app_user.dart
  [ ] services/
    [ ] auth_service.dart
    [ ] firestore_service.dart
    [ ] local_db_service.dart
    [ ] prefs_service.dart
    [ ] books_api_service.dart
  [ ] repositories/
    [ ] book_repository.dart
  [ ] providers/
    [ ] auth_provider.dart
    [ ] book_provider.dart
    [ ] settings_provider.dart
  [x] screens/
    [x] splash_screen.dart      # placeholder langkah 4
    [x] login_screen.dart       # placeholder langkah 4
    [x] register_screen.dart    # placeholder langkah 4
    [x] home_screen.dart        # placeholder langkah 4
    [x] add_book_screen.dart    # placeholder langkah 4
    [x] book_detail_screen.dart # placeholder langkah 4
    [x] edit_book_screen.dart   # placeholder langkah 4
    [x] collection_screen.dart  # placeholder langkah 4
    [x] profile_screen.dart     # placeholder langkah 4
    [x] scan_isbn_screen.dart   # placeholder langkah 4
  [ ] widgets/
    [ ] book_card.dart  status_chip.dart  app_drawer.dart
    [ ] cover_image.dart  empty_state.dart  error_box.dart
    [ ] scan_overlay.dart  book_form.dart
[x] assets/fonts/
[ ] screenshots/
[x] test/widget_test.dart       # smoke test PustakaApp
[x] README.md
```

## Tabel Modul → File & Layar

| Modul | File / Layar |
|---|---|
| Job 1 — Pengenalan Flutter | `lib/main.dart`, `README.md`, struktur `lib/` |
| Job 2 — Dasar Dart | — |
| Job 3 — OOP & Async | — |
| Job 4 — Widget | `lib/main.dart`, 10 layar placeholder di `lib/screens/*_screen.dart` |
| Job 5 — Layout Dasar | — |
| Job 6 — Responsif & Reusable | — |
| Job 7 — Sesuai Lab Sheet | — |
| Job 8 — Navigasi | `lib/app/routes.dart`, `lib/screens/splash_screen.dart` (navigasi uji sementara) |
| Job 9 — State Management | — |
| Job 10 — Penyimpanan Lokal | — |
| Job 11 — Sesuai Lab Sheet | — |
| Job 12 — Firebase | — |
| REST API (Google Books) | — |

## Sumber Luar

### Font
- **Fraunces** — SIL Open Font License 1.1: https://fonts.google.com/specimen/Fraunces
- **Source Sans 3** — SIL Open Font License 1.1: https://fonts.google.com/specimen/Source+Sans+3

### Paket Dart/Flutter (`pubspec.yaml`)
Saat ini terpasang di `pubspec.yaml`:
- `flutter` (SDK)
- `cupertino_icons` (`^1.0.8`)
- `flutter_test` (SDK, `dev_dependencies`)
- `flutter_lints` (`^6.0.0`, `dev_dependencies`)

Paket wajib proyek (belum berhasil ditambahkan karena kendala TLS ke `https://pub.dev` saat setup):
- `provider`, `shared_preferences`, `sqflite`, `path`, `http`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `mobile_scanner`

## Catatan API Key

Endpoint dasar Google Books Volumes API (`https://www.googleapis.com/books/v1/volumes`) dapat dipakai tanpa kunci API. Apabila kunci API digunakan, simpan hanya di `lib/config/api_config.dart` dan jangan di-hardcode di tempat lain.
