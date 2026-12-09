# PRD — PustakaMini: Katalog Buku

Mata kuliah: Pengembangan Aplikasi Mobile (TIN6145) · Proyek Akhir · Kelompok 3 orang
Platform: Android (Flutter + Dart, null safety)

---

## 1. Ringkasan

PustakaMini adalah katalog buku pribadi untuk perpustakaan kecil atau koleksi pribadi. Pengguna dapat menambah buku (manual atau otomatis dari REST API Google Books), mencari, menandai favorit, mengubah status Tersedia/Dipinjam, serta mengedit dan menghapus. Data utama disimpan di **Cloud Firestore** dan di-*cache* di **SQLite**, sehingga katalog tetap bisa dibuka saat offline.

## 2. Latar Belakang, Masalah, Tujuan

- **Latar belakang:** koleksi buku pribadi/perpustakaan kecil sering dicatat manual (kertas/spreadsheet) dan sulit dicari.
- **Masalah:** sulit mengetahui buku apa yang dimiliki, mana yang sedang dipinjam, dan mengisi data buku satu per satu itu melelahkan.
- **Tujuan:**
  1. Katalog yang cepat dicari dan tersinkron antarperangkat.
  2. Pengisian data buku otomatis via REST API.
  3. Memenuhi seluruh cakupan modul Job 1–12 pada instruksi proyek.

## 3. Pengguna Sasaran

Mahasiswa/pembaca dengan koleksi buku pribadi, dan pengelola perpustakaan kecil (komunitas, kelas, kos).

## 4. Ruang Lingkup

**Termasuk (MVP wajib):** registrasi/login/logout, CRUD buku, pencarian, filter favorit, toggle status & favorit, tambah buku via REST API, cache lokal, pengaturan tema & tampilan katalog, drawer.
**Fitur tambahan terpilih:** Pindai ISBN lewat kamera (lihat F13 dan §17).
**Tidak termasuk:** iOS/web, pembayaran, fitur sosial, notifikasi push server.

## 5. Kebutuhan Fungsional

| ID | Kebutuhan | Prioritas |
|---|---|---|
| F1 | Splash cek sesi Firebase: ada → Beranda, tidak → Login | Wajib |
| F2 | Registrasi (nama, email, sandi min. 6 karakter, ulangi sandi); profil disimpan di Firestore | Wajib |
| F3 | Login email + sandi; pesan error jelas | Wajib |
| F4 | Logout (drawer) → signOut + kembali ke Login | Wajib |
| F5 | Beranda "Rak buku": list/grid, cari judul/penulis, filter "Favorit saja", penanda sinkron | Wajib |
| F6 | Tambah buku: form manual + cari via Google Books (isi otomatis), state memuat/gagal/coba lagi | Wajib |
| F7 | Detail buku: sampul, info, toggle status, toggle favorit, Edit, Hapus (dialog konfirmasi) | Wajib |
| F8 | Edit buku → kembali ke Detail dengan data terbaru | Wajib |
| F9 | Favorit & Dipinjam: tab filter koleksi; empty state | Wajib |
| F10 | Profil & Pengaturan: info akun dari Firestore, mode gelap, grid/list (SharedPreferences) | Wajib |
| F11 | Cache lokal SQLite; baca dari cache saat offline, sinkron saat online | Wajib |
| F12 | Tema terang (krem + merah marun) dan tema gelap | Wajib |
| F13 | **Pindai ISBN:** di layar Tambah buku, tombol "Pindai ISBN" membuka kamera, membaca barcode, lalu mengisi form otomatis dari Google Books (`isbn:<kode>`). Jika kamera ditolak/tidak ada, atau ISBN tidak ditemukan, pengguna bisa mengetik ISBN manual atau mengisi form biasa | Tambahan |

## 6. Peta Layar & Alur

Mengikuti user flow dan wireframe.

| # | Layar | Route | Keterangan |
|---|---|---|---|
| 1 | Splash | `/` | cek sesi Firebase |
| 2 | Masuk | `/login` | email + sandi |
| 3 | Registrasi | `/register` | buat akun |
| 4 | Beranda/Katalog | `/home` | list/grid, cari, filter, FAB "+ Tambah buku", drawer |
| 5 | Drawer | — | Beranda, Favorit & Dipinjam, Profil & Pengaturan, Keluar |
| 6 | Tambah buku | `/book/add` | manual + REST |
| 7 | Detail buku | `/book/detail` | args: `bookId` |
| 8 | Edit buku | `/book/edit` | args: `Book`, mengembalikan data terbaru |
| 9 | Favorit & Dipinjam | `/collection` | 2 tab |
| 10 | Profil & Pengaturan | `/profile` | tema, tampilan |
| 11 | Pindai ISBN | `/book/scan` | kamera; mengembalikan kode ISBN ke layar Tambah buku |

Total halaman: 10 layar + drawer, memenuhi syarat ≥ 5 halaman. State tambahan: memuat, gagal terhubung, konfirmasi hapus, favorit kosong, izin kamera ditolak, ISBN tidak ditemukan.

Alur pindai: Tambah buku → tombol Pindai ISBN → `/book/scan` → barcode terbaca → `pop(isbn)` → Tambah buku memanggil API → form terisi → Simpan ke katalog. Layar pindai belum ada di wireframe/mockup, jadi desain mengikuti gaya yang sama (latar gelap penuh dengan bingkai pindai, tombol kembali, dan tautan "Ketik ISBN manual").

Alur singkat: Splash → (sesi ada) Beranda / (tidak) Login ⇄ Registrasi → Beranda → Tambah / Detail → Edit; Drawer → Favorit & Dipinjam / Profil / Keluar.

## 7. Desain Antarmuka

- **Tema terang:** latar krem (~`#F5EBDD`), aksen merah marun (~`#8B3226`), teks cokelat tua (~`#2A1D14`).
- **Tipografi:** heading serif, isi sans-serif.
- Tombol utama marun solid; kolom input bergaris bawah; kartu buku dengan sampul kiri, status ● Tersedia / ○ Dipinjam, ikon hati di kanan.
- Placeholder sampul: kotak berwarna dengan inisial judul bila `coverUrl` kosong/gagal.
- Wajib: tidak overflow, `SafeArea`, `MediaQuery`/`LayoutBuilder` untuk grid responsif.

## 8. Model Data

**Book**

| Field | Tipe | Catatan |
|---|---|---|
| id | String | ID dokumen Firestore |
| title | String | wajib |
| author | String | wajib |
| coverUrl | String? | dari API atau manual |
| isbn | String? | ISBN-13/10, dari pindai atau manual |
| description | String? | ringkasan |
| notes | String? | catatan pribadi |
| isBorrowed | bool | false = Tersedia |
| isFavorite | bool | |
| createdAt / updatedAt | DateTime | `fromJson` + `toMap` |

**AppUser:** `uid`, `name`, `email`, `createdAt`.

**Firestore**
```
users/{uid}                -> AppUser
users/{uid}/books/{bookId} -> Book
```

**SQLite** tabel `books` (kolom sama + `ownerUid`, `synced`), `ownerUid` untuk memisahkan data antarakun.

**SharedPreferences:** `isDarkMode` (bool), `catalogView` (`grid`/`list`).

## 9. Arsitektur & Alur Data

- **Frontend:** Flutter (screens, widgets, Provider).
- **Backend (BaaS, public cloud):** Firebase Authentication + Cloud Firestore.
- **Lokal:** SQLite (sqflite) untuk cache data utama; SharedPreferences untuk pengaturan.
- **REST API:** Google Books Volumes API (`https://www.googleapis.com/books/v1/volumes?q=...`) lewat package `http`. Pencarian ISBN memakai `q=isbn:<kode>`.
- **Kamera:** `mobile_scanner` untuk membaca barcode EAN-13 (ISBN).
- **Alur baca:** UI → `BookProvider` → `BookRepository` → SQLite (tampil cepat) → Firestore (sinkron) → perbarui SQLite → `notifyListeners`.
- **Alur tulis:** UI → Provider → Repository → Firestore + SQLite.
- **Strategi offline:** baca selalu dari SQLite; tulis ke SQLite dengan `synced=false`, dorong ke Firestore saat online.
- **Model layanan:** BaaS (Firebase); **deployment:** public cloud (Google Cloud).

## 10. Pemetaan Modul Instruksi → Implementasi

| Modul | Bukti di aplikasi | PJ |
|---|---|---|
| Job 1 Pengenalan Flutter | Berjalan di emulator, struktur `lib/` rapi, README | Orang 1 |
| Job 2 Dasar Dart | null safety, List/Map, fungsi bantu di `core/utils` | Orang 3 |
| Job 3 OOP & async | Class `Book`/`AppUser` (constructor, `fromJson`, `toMap`), `async/await` + `try-catch` | Orang 2 |
| Job 4 Widget | `MaterialApp`, `Scaffold`, `AppBar`, Stateless + Stateful, Text/Image/Button | Orang 1 |
| Job 5 Layout dasar | Row, Column, Container, Padding, Stack/Expanded (halaman Detail & kartu) | Orang 1 |
| Job 6 Responsif & reusable | ListView/GridView, `BookCard` & `StatusChip` (reusable), MediaQuery/SafeArea | Orang 1 |
| Job 7 | Sesuai lab sheet (lihat catatan §15) | Orang 3 |
| Job 8 Navigasi | ≥ 5 halaman, named route, kirim/kembalikan data, Drawer | Orang 1 |
| Job 9 State management | `ChangeNotifier` + `Provider` (Auth, Book, Settings) | Orang 3 |
| Job 10 Penyimpanan lokal | SharedPreferences + sqflite | Orang 2 |
| Job 11 | Sesuai lab sheet (lihat catatan §15) | Orang 3 |
| Job 12 Firebase | Auth (daftar/login/logout) + Firestore (profil & buku) | Orang 2 |
| REST API | Google Books via `http`, model `fromJson`, `FutureBuilder`, loading/error, timeout, HTTPS | Orang 3 |
| Fitur Pindai ISBN | `scan_isbn_screen.dart` (UI + izin kamera, O1), `fetchByIsbn()` di `books_api_service.dart` + validasi ISBN (O3), field `isbn` di model/Firestore/SQLite (O2) | O1 + O2 + O3 |

## 11. Kebutuhan Non-Fungsional

- Berjalan tanpa crash di Android emulator/perangkat; tidak overflow di layar ponsel lazim.
- Timeout REST 10 detik; semua panggilan jaringan dibungkus `try-catch`.
- Izin kamera diminta saat runtime (`CAMERA` di `AndroidManifest.xml`); aplikasi tetap bisa dipakai penuh bila izin ditolak.
- Hanya HTTPS. Kunci API (bila dipakai) di `lib/config/api_config.dart` dan dicatat di README. Google Books dasar dapat dipakai tanpa kunci.
- Tidak ada service account/kata sandi pribadi di repo. `firebase_options.dart` / `google-services.json` boleh ikut.
- Firestore Security Rules: pengguna hanya mengakses `users/{uid}/**` miliknya.
- Dapat dijalankan penguji hanya dengan `flutter pub get`.

## 12. Dependensi (pubspec.yaml)

`provider`, `shared_preferences`, `sqflite`, `path`, `http`, `firebase_core`, `firebase_auth`, `cloud_firestore`, `mobile_scanner` (Pindai ISBN).
Opsional: `connectivity_plus`.

## 13. Rencana Pengujian

| Skenario | Hasil diharapkan |
|---|---|
| Registrasi valid / email sudah dipakai / sandi < 6 | Berhasil / pesan error / validasi |
| Login benar/salah, logout | Masuk Beranda / error / kembali ke Login |
| Tambah buku manual & via API | Muncul di katalog, tersimpan di Firestore + SQLite |
| API timeout / tanpa internet | Pesan "Gagal terhubung" + tombol Coba lagi, form manual tetap bisa dipakai |
| Edit, hapus (konfirmasi) | Data berubah / hilang dari Firestore + cache |
| Toggle status & favorit | Tersimpan langsung, tampil di tab Koleksi |
| Pindai ISBN valid (mis. buku yang ada di Google Books) | Form terisi otomatis, dapat disimpan |
| Pindai barcode bukan ISBN / ISBN tidak ditemukan | Pesan "ISBN tidak ditemukan", bisa ketik manual atau isi form biasa |
| Izin kamera ditolak | Pesan penjelasan + opsi ketik ISBN manual, tanpa crash |
| ISBN yang sudah ada di katalog | Peringatan duplikat sebelum menyimpan |
| Tutup & buka ulang aplikasi | Data dan pengaturan tema tetap ada |
| Mode offline | Katalog tetap tampil dari cache |
| Rotasi/ukuran layar kecil | Tanpa overflow |

## 14. Pembagian Tugas (3 orang)

| Anggota | Fokus | Cakupan |
|---|---|---|
| Orang 1 | Frontend & UI/UX | Job 1, 4, 5, 6, 8 |
| Orang 2 | Backend & Database | Job 3, 10, 12 |
| Orang 3 | Integrasi & Pengujian | Job 2, 7, 9, 11, REST API |

**PPT (12–16 slide):** Orang 1 → slide 2, 4, 8, 9 · Orang 2 → slide 5, 6, 13 · Orang 3 → slide 7, 10, 11, 12, 14, 15 · Bersama → slide 1, 3, 16.

**Tugas tambahan Pindai ISBN:** Orang 1 → layar & izin kamera; Orang 2 → field `isbn` + cek duplikat di repository; Orang 3 → `fetchByIsbn`, validasi ISBN, dan pengujian.

**Kontrak antaranggota (sepakati di awal):** Orang 2 menyerahkan model `Book`/`AppUser` + `BookRepository` interface lebih dulu; Orang 3 membuat `BookProvider` di atas interface itu (bisa pakai repository palsu); Orang 1 membangun UI di atas Provider.

## 15. Milestone

| Tahap | Isi |
|---|---|
| 1. Perencanaan | Setup repo, struktur folder, model data, kontrak interface |
| 2. Paralel | UI (O1) · Firebase + SQLite (O2) · Provider + REST (O3) |
| 3. Integrasi | Sambungkan UI ↔ Provider ↔ Repository |
| 4. Pengujian | Jalankan skenario §13, perbaiki bug |
| 5. Pengumpulan | README, screenshots, PPT, `flutter clean`, ZIP |

Catatan: isi Job 7 dan Job 11 tidak dijabarkan di dokumen instruksi, jadi **sesuaikan dengan lab sheet** lalu tambahkan fitur kecil yang membuktikannya (tulis di tabel §10).

## 16. Produk yang Dikumpulkan

- `TIN6145_ProyekAkhir_Kelompok<N>_PustakaMini.zip` (tanpa `build/` dan `.dart_tool/`, sudah `flutter clean`; berisi `README.md` + folder `screenshots/`).
- `TIN6145_ProyekAkhir_Kelompok<N>_PustakaMini.pptx`.

README memuat: nama aplikasi, anggota, langkah menjalankan, akun uji, tabel pemetaan modul → file & layar, daftar sumber luar.

## 17. Saran Fitur Tambahan

Pilih 1–2 saja agar tidak mengganggu MVP.

| Fitur | Manfaat | Usaha | Catatan |
|---|---|---|---|
| **Detail peminjam + tenggat** | Saat status Dipinjam, isi nama peminjam & tanggal kembali; tanda "terlambat" di kartu | Rendah | Paling relevan dengan konsep perpustakaan kecil; cuma tambah 2 field di `Book` |
| ✅ **Pindai ISBN (kamera)** — *dipilih, lihat F13* | Scan barcode → otomatis isi data dari Google Books | Sedang | Pakai `mobile_scanner`; kuat sebagai nilai tambah demo |
| **Statistik rak** | Total buku, % dipinjam, jumlah favorit (kartu/grafik sederhana di Profil) | Rendah | Hitung dari Provider, tanpa API baru |
| **Sortir & filter lanjutan** | Urut judul/penulis/terbaru, filter kategori/tag | Rendah | Tambah field `categories` (Google Books menyediakannya) |
| **Ekspor/impor CSV** | Cadangan dan migrasi koleksi | Sedang | |
| **Pengingat jatuh tempo** | Notifikasi lokal saat buku dipinjam mendekati tenggat | Sedang | `flutter_local_notifications`; ikut fitur peminjam |
| **Progres baca** | Status "Ingin dibaca / Sedang / Selesai" | Rendah | |

**Terpilih:** Pindai ISBN. Jika waktu longgar, tambahkan Detail peminjam + tenggat atau Statistik rak (keduanya murah dan tidak berisiko bagi modul wajib).

**Detail teknis Pindai ISBN:** hanya terima EAN-13 berawalan 978/979 (validasi checksum), debounce agar satu barcode diproses sekali, matikan kamera saat layar ditutup, dan gunakan emulator dengan kamera virtual atau perangkat fisik untuk uji. Konfirmasi versi `mobile_scanner` yang cocok dengan Flutter kelas sebelum dipakai.
