// Konfigurasi Firebase untuk PustakaMini (proyek: pustaka-mini).
//
// Berkas ini dihasilkan dari konfigurasi aplikasi Android
// `android/app/google-services.json`. Bila proyek Firebase, nama paket, atau
// aplikasi Android berubah, jalankan ulang:
//
//   flutterfire configure
//
// Catatan: konfigurasi klien Firebase (apiKey, appId, dll.) bukan rahasia
// server; keamanan data diatur oleh `firestore.rules` dan Firebase Auth.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Opsi Firebase per platform.
class DefaultFirebaseOptions {
  const DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'PustakaMini saat ini hanya menargetkan Android.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Platform ${defaultTargetPlatform.name} belum dikonfigurasi. '
          'Jalankan `flutterfire configure` untuk menambahkannya.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAIrwLR0QeDESIMb4OeK1x4MV2zm_Nj39M',
    appId: '1:308366428672:android:95c35af17abe2f91d726e5',
    messagingSenderId: '308366428672',
    projectId: 'pustaka-mini',
    storageBucket: 'pustaka-mini.firebasestorage.app',
  );
}
