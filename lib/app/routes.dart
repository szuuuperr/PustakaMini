import 'package:flutter/material.dart';

import '../models/book.dart';
import '../screens/add_book_screen.dart';
import '../screens/api_book_list_screen.dart';
import '../screens/book_detail_screen.dart';
import '../screens/collection_screen.dart';
import '../screens/edit_book_screen.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/scan_isbn_screen.dart';
import '../screens/splash_screen.dart';

/// Konstanta nama route untuk seluruh layar PustakaMini.
class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static const String bookAdd = '/book/add';
  static const String bookScan = '/book/scan';
  static const String bookDetail = '/book/detail';
  static const String bookEdit = '/book/edit';

  static const String apiBookList = '/book/api';

  static const String collection = '/collection';
  static const String profile = '/profile';
}

/// Generator route terpusat agar navigasi bernama dan argumen konsisten.
class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.home => const HomeScreen(),

      AppRoutes.bookAdd => const AddBookScreen(),
      AppRoutes.bookScan => const ScanIsbnScreen(),
      AppRoutes.bookDetail => _buildDetailRoute(settings.arguments),
      AppRoutes.bookEdit => _buildEditRoute(settings.arguments),

      // Halaman pencarian buku dari Google Books API.
      AppRoutes.apiBookList => const ApiBookListScreen(),

      AppRoutes.collection => const CollectionScreen(),
      AppRoutes.profile => const ProfileScreen(),

      // Route tak dikenal diarahkan ke SplashScreen.
      _ => const SplashScreen(),
    };

    return MaterialPageRoute<dynamic>(builder: (_) => page, settings: settings);
  }

  static Widget _buildDetailRoute(Object? arguments) {
    if (arguments is String && arguments.trim().isNotEmpty) {
      return BookDetailScreen(bookId: arguments);
    }

    return const _InvalidRouteArgsScreen(
      title: 'Detail Buku',
      message: 'ID buku tidak ditemukan atau tidak valid.',
    );
  }

  static Widget _buildEditRoute(Object? arguments) {
    if (arguments is Book) {
      return EditBookScreen(book: arguments);
    }

    return const _InvalidRouteArgsScreen(
      title: 'Edit Buku',
      message: 'Data buku tidak ditemukan atau tidak valid.',
    );
  }
}

/// Halaman fallback ketika argumen navigasi tidak valid.
class _InvalidRouteArgsScreen extends StatelessWidget {
  const _InvalidRouteArgsScreen({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
