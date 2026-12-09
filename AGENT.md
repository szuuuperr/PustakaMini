# AGENT.md — PustakaMini (Flutter)

Panduan untuk AI coding agent dan anggota tim. Baca bersama `PRD.md` (sumber kebenaran fitur).

## 1. Konteks

Aplikasi Flutter **PustakaMini: Katalog Buku**, proyek akhir TIN6145, dikerjakan 3 orang. Target Android. Stack: Flutter stabil, Dart null safety, Provider, Firebase Auth + Cloud Firestore, sqflite, SharedPreferences, `http` (Google Books API), `mobile_scanner` (Pindai ISBN).

Prioritas: (1) semua modul instruksi terbukti ada, (2) aplikasi tidak crash, (3) kode rapi dan dipahami semua anggota. Jangan menambah fitur di luar PRD kecuali diminta.

## 2. Perintah

```bash
flutter pub get
flutter run
flutter analyze
flutter test
dart format lib test
flutter clean   # wajib sebelum ZIP
```

`flutter analyze` harus bersih sebelum commit.

## 3. Struktur Folder

```
lib/
  main.dart                 # init Firebase, MultiProvider, MaterialApp
  app/
    routes.dart             # named route + AppRoutes constants
    theme.dart              # tema terang (krem + marun) & gelap
  config/
    api_config.dart         # base URL & (opsional) API key
  core/
    utils/                  # fungsi bantu murni (validator, formatter)
    constants.dart
  models/
    book.dart               # Book: constructor, fromJson, toMap, copyWith
    app_user.dart
  services/
    auth_service.dart       # FirebaseAuth
    firestore_service.dart  # CRUD users/{uid}/books
    local_db_service.dart   # sqflite
    prefs_service.dart      # SharedPreferences
    books_api_service.dart  # http -> Google Books (timeout, try-catch)
  repositories/
    book_repository.dart    # gabung Firestore + SQLite (cache/sinkron)
  providers/
    auth_provider.dart
    book_provider.dart
    settings_provider.dart
  screens/
    splash_screen.dart  login_screen.dart  register_screen.dart
    home_screen.dart  add_book_screen.dart  book_detail_screen.dart
    edit_book_screen.dart  collection_screen.dart  profile_screen.dart
    scan_isbn_screen.dart   # kamera + mobile_scanner, pop(isbn)
  widgets/
    book_card.dart  status_chip.dart  app_drawer.dart
    cover_image.dart  empty_state.dart  error_box.dart
    scan_overlay.dart       # bingkai pindai
assets/
screenshots/
README.md
```

Aturan lapisan: **UI → Provider → Repository → Service**. Widget tidak boleh memanggil Firebase/sqflite/http langsung. Model dan service tidak mengimpor widget.

## 4. Pembagian Kepemilikan (hindari konflik merge)

| Orang | Fokus | Memiliki folder/file |
|---|---|---|
| 1 | Frontend & UI/UX | `screens/`, `widgets/`, `app/` |
| 2 | Backend & DB | `models/`, `services/` (auth, firestore, local_db, prefs), `repositories/`, `firebase_options.dart` |
| 3 | Integrasi & Tes | `providers/`, `services/books_api_service.dart`, `config/`, `core/utils/` (termasuk `isbn_utils.dart`), `test/` |

Mengubah file milik orang lain: komunikasikan dulu atau lewat PR dengan reviewer pemilik. Perubahan pada `models/book.dart` memerlukan persetujuan Orang 1, 2, dan 3 karena memengaruhi semua lapisan.

## 5. Git

- Satu repo GitHub. Branch: `main` (stabil), `feat/<nama>-<fitur>`.
- Commit kecil, pesan jelas (`feat: tambah BookCard`, `fix: overflow detail`).
- Merge ke `main` lewat PR, minimal satu review. Jangan push langsung ke `main`.
- Jangan commit: `build/`, `.dart_tool/`, service account, kata sandi pribadi.

## 6. Konvensi Kode

- Null safety penuh; hindari `!` kecuali terbukti aman. Gunakan `?`, `??`, pemeriksaan null.
- File `snake_case.dart`, class `PascalCase`, anggota `camelCase`. Tambahkan `const` bila bisa.
- Widget besar dipecah; sebisa mungkin `StatelessWidget`, `StatefulWidget` hanya bila butuh state lokal (form, tab, animasi).
- Semua operasi `Future` memakai `async/await` + `try-catch`. Provider mengekspos status: `loading`, `error`, `data`.
- Jangan hard-code warna/gaya di layar; pakai `Theme.of(context)` dari `app/theme.dart`.
- Teks UI dalam Bahasa Indonesia. Komentar secukupnya, kode jelas lebih baik.
- Hindari kode berulang: ambil pola yang dipakai ≥ 2 kali menjadi widget/fungsi bersama.

## 7. Model Data (ringkas)

`Book`: `id, title, author, isbn?, coverUrl?, description?, notes?, isBorrowed, isFavorite, createdAt, updatedAt` dengan `fromJson/fromMap`, `toMap`, `copyWith`.
`AppUser`: `uid, name, email, createdAt`.

Firestore: `users/{uid}` dan `users/{uid}/books/{bookId}`.
SQLite `books`: kolom `Book` + `ownerUid`, `synced` (0/1).
SharedPreferences: `isDarkMode`, `catalogView` (`grid`/`list`).

## 8. Aturan Data & Sinkron

- Baca katalog dari SQLite lebih dulu, lalu segarkan dari Firestore dan perbarui cache.
- Tulis (tambah/ubah/hapus/toggle) ke Firestore dan SQLite. Bila offline, simpan lokal dengan `synced=0` dan sinkronkan saat online.
- Filter data selalu berdasarkan `ownerUid`/`uid` aktif. Bersihkan cache lokal atau pisahkan per-uid saat logout.
- Firestore Security Rules: akses hanya `request.auth.uid == uid`.

## 9. REST API (Google Books)

- Endpoint: `https://www.googleapis.com/books/v1/volumes?q=<kata>&maxResults=10`. Hanya HTTPS.
- Panggil lewat `http` dengan `.timeout(Duration(seconds: 10))` dan `try-catch` (`TimeoutException`, `SocketException`, status ≠ 200).
- Petakan ke model dengan `fromJson` (null-safe: `volumeInfo.title`, `authors`, `description`, `imageLinks.thumbnail`). Ubah `http://` sampul menjadi `https://`.
- UI memakai `FutureBuilder` atau status Provider: memuat (tombol nonaktif), gagal ("Gagal terhubung" + Coba lagi, form manual tetap tersedia), sukses (isi otomatis).
- **Cari via ISBN:** `...volumes?q=isbn:<isbn>&maxResults=1` lewat `fetchByIsbn(String isbn)`. Kembalikan `Book?` (null bila `totalItems == 0`) dan tangani error yang sama seperti pencarian kata kunci.
- Kunci API bila dipakai hanya di `config/api_config.dart`, dicatat di README, dan tidak di-hardcode di tempat lain.

## 10. UI/UX Acuan

Ikuti wireframe dan mockup yang ada. Tema terang: latar krem `~#F5EBDD`, aksen marun `~#8B3226`, teks cokelat tua `~#2A1D14`, heading serif, isi sans-serif. Ambil nilai pastinya dari `theme.dart` (jadikan satu tempat).

Wajib: `SafeArea`, tanpa overflow (uji layar kecil, `Expanded/Flexible`, teks `overflow: ellipsis`), grid responsif lewat `MediaQuery`/`LayoutBuilder`, minimal dua widget reusable (`BookCard`, `StatusChip`), state kosong/memuat/error di tiap layar yang relevan.

## 10a. Fitur Pindai ISBN

- Alur: `AddBookScreen` → `Navigator.pushNamed('/book/scan')` → `ScanIsbnScreen` membaca barcode → `Navigator.pop(context, isbn)` → `AddBookScreen` memanggil `BookProvider.fetchByIsbn` → isi form → Simpan.
- Terima hanya EAN-13 berawalan 978/979 dengan checksum valid (fungsi `isValidIsbn13` di `core/utils/isbn_utils.dart`, ditulis Orang 3 beserta unit test). Normalisasi ISBN-10 ke ISBN-13 bila perlu.
- Satu pembacaan saja per sesi pindai (hentikan detektor setelah hasil pertama yang valid), dispose controller kamera di `dispose()`.
- Izin: tambahkan `<uses-permission android:name="android.permission.CAMERA"/>` di `AndroidManifest.xml`; periksa `minSdkVersion` sesuai dokumentasi `mobile_scanner`. Tangani izin ditolak: tampilkan pesan + tautan "Ketik ISBN manual". Jangan crash.
- State UI: memuat (tombol nonaktif), ISBN tidak ditemukan, gagal terhubung (Coba lagi), duplikat ISBN (peringatan sebelum simpan, cek di `BookRepository`).
- Layar pindai belum ada di wireframe: buat sederhana sesuai tema, lalu tambahkan screenshot-nya ke PRD/PPT.

## 11. Navigasi

Named route di `app/routes.dart`: `/`, `/login`, `/register`, `/home`, `/book/add`, `/book/scan`, `/book/detail`, `/book/edit`, `/collection`, `/profile`.
Kirim data lewat `arguments`; `Edit` mengembalikan data lewat `Navigator.pop(context, result)`. `Drawer` ada di Beranda dan memuat Beranda, Favorit & Dipinjam, Profil & Pengaturan, Keluar. Logout: `signOut` lalu `pushNamedAndRemoveUntil('/login')`.

## 12. Dependensi

Wajib di `pubspec.yaml`: `provider`, `shared_preferences`, `sqflite`, `path`, `http`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `mobile_scanner` (Pindai ISBN). Tambahan hanya bila disepakati tim; catat di README.

## 13. Jangan Dilakukan

- Memanggil Firebase/sqflite/http langsung dari widget.
- Menyimpan secret (service account, sandi) di repo.
- Memakai `http://` untuk API.
- Menggunakan `localStorage`-style hack atau variabel global untuk state lintas halaman (pakai Provider).
- Menyalin kode luar tanpa mencantumkan sumber di README.
- Mengakses kamera di luar `ScanIsbnScreen`, atau membiarkan kamera menyala setelah layar ditutup.
- Mengubah struktur folder atau model data tanpa kesepakatan tim.
- Membiarkan `print` debug atau `TODO` tanpa penjelasan di kode final.

## 14. Definition of Done (per fitur)

1. Berfungsi di emulator tanpa crash, termasuk jalur gagal (offline/timeout).
2. Tidak overflow di layar kecil.
3. `flutter analyze` bersih, `dart format` dijalankan.
4. Terpetakan ke modul (file + layar) di README.
5. Screenshot ditambahkan ke `screenshots/`.
6. PR sudah direview.

## 15. Checklist Pengumpulan

- [ ] Semua modul Job 1–12 + REST API terbukti dan tercatat di README (tabel modul → file & layar)
- [ ] Job 7 dan Job 11 diterapkan sesuai lab sheet
- [ ] Pindai ISBN: diuji di perangkat/emulator, izin kamera ditolak tidak crash, `mobile_scanner` dicatat di README
- [ ] README: nama aplikasi, anggota, langkah jalankan, akun uji, sumber luar, catatan API key
- [ ] `screenshots/` berisi tiap halaman utama
- [ ] `flutter clean`, tanpa `build/` dan `.dart_tool/`
- [ ] Nama berkas: `TIN6145_ProyekAkhir_Kelompok<N>_PustakaMini.zip` dan `.pptx`
- [ ] PPT 12–16 slide sesuai struktur; setiap anggota siap menjelaskan semua bagian
- [ ] Diuji dari ZIP bersih: `flutter pub get` lalu `flutter run`
