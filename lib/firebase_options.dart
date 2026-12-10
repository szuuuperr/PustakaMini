// Konfigurasi Firebase untuk PustakaMini.
//
// PENTING: berkas ini adalah PLACEHOLDER. Ganti dengan hasil perintah:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure --project=<id-proyek-firebase-anda>
//
// Perintah tersebut menimpa berkas ini sekaligus membuat
// `android/app/google-services.json` dan mendaftarkan aplikasi Android.
// Aktifkan juga metode masuk "Email/Password" di Firebase Console
// (Authentication > Sign-in method) serta buat database Cloud Firestore.
//
// Selama placeholder dipakai, aplikasi akan melempar pesan yang jelas saat
// `DefaultFirebaseOptions.currentPlatform` diakses (lihat lib/main.dart).
//
// Bentuk berkas hasil `flutterfire configure` (isi nilai dengan milik proyek
// Firebase Anda):
//
// class DefaultFirebaseOptions {
//   static FirebaseOptions get currentPlatform => const FirebaseOptions(
//     apiKey: '...',
//     appId: '...',
//     messagingSenderId: '...',
//     projectId: '...',
//     authDomain: '...',
//     storageBucket: '...',
//   );
// }

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Opsi Firebase per platform.
///
/// Ganti seluruh isi berkas ini dengan hasil `flutterfire configure`.
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase belum dikonfigurasi. Jalankan `flutterfire configure` di root '
      'proyek, lalu ganti lib/firebase_options.dart dengan berkas hasilnya.',
    );
  }
}
