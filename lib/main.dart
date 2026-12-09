import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app/routes.dart';
import 'app/theme.dart';
// SEMENTARA: stub AuthProvider, BookProvider, & SettingsProvider;
// diganti provider asli dan inisialisasi Firebase saat integrasi.
import 'dev/auth_provider_stub.dart';
import 'dev/book_provider_stub.dart';
import 'dev/settings_provider_stub.dart';

void main() {
  runApp(const PustakaApp());
}

/// Root widget aplikasi PustakaMini.
class PustakaApp extends StatelessWidget {
  const PustakaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // SEMENTARA: MultiProvider memakai stub; diganti provider asli dan
    // inisialisasi Firebase saat bagian Orang 2 dan 3 diserahkan.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<BookProvider>(create: (_) => BookProvider()),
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
