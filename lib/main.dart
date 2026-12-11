import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/routes.dart';
import 'app/theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/book_provider.dart';
import 'providers/settings_provider.dart';
import 'services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await PrefsService().init();
  } catch (error) {
    // Firebase belum dikonfigurasi (lihat lib/firebase_options.dart).
    runApp(_SetupRequiredApp(message: error.toString()));
    return;
  }

  runApp(const PustakaApp());
}

/// Root widget aplikasi PustakaMini.
class PustakaApp extends StatelessWidget {
  const PustakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        // UID pengguna disalin ke BookProvider setiap status login berubah.
        ChangeNotifierProxyProvider<AuthProvider, BookProvider>(
          create: (_) => BookProvider(),
          update: (_, auth, books) {
            final provider = books ?? BookProvider();
            final uid = auth.user?.uid;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              unawaited(provider.setUser(uid));
            });
            return provider;
          },
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<SettingsProvider>().themeMode;
          return MaterialApp(
            title: 'Pustaka Mini',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(lightPalette, Brightness.light),
            darkTheme: buildTheme(darkPalette, Brightness.dark),
            themeMode: themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}

/// Ditampilkan saat Firebase belum dikonfigurasi sehingga aplikasi tetap
/// terbuka dengan instruksi yang jelas, bukan layar kosong.
class _SetupRequiredApp extends StatelessWidget {
  const _SetupRequiredApp({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pustaka Mini',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(lightPalette, Brightness.light),
      darkTheme: buildTheme(darkPalette, Brightness.dark),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konfigurasi Firebase belum selesai',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Jalankan perintah berikut di root proyek, lalu build ulang '
                    'aplikasi:',
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    'flutterfire configure',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
