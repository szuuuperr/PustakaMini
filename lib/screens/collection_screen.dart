import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
// SEMENTARA: stub BookProvider; diganti saat integrasi.
import '../dev/book_provider_stub.dart';
import '../dev/book_stub.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_box.dart';

/// Layar 9: Favorit & Dipinjam — koleksi khusus buku favorit dan yang sedang dipinjam.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Text(
                  'Koleksi khusus',
                  style: textTheme.headlineLarge?.copyWith(fontSize: 32),
                ),
              ),
              const TabBar(
                tabs: [
                  Tab(height: 44, text: 'Favorit'),
                  Tab(height: 44, text: 'Dipinjam'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _CollectionTabContent(
                      bookProvider: bookProvider,
                      books: bookProvider.favorites,
                      emptyIcon: Icons.favorite_border,
                      emptyTitle: 'Belum ada favorit',
                      emptyMessage: 'Ketuk ikon hati pada sebuah buku untuk menyimpannya di sini.',
                    ),
                    _CollectionTabContent(
                      bookProvider: bookProvider,
                      books: bookProvider.borrowed,
                      emptyIcon: Icons.menu_book_outlined,
                      emptyTitle: 'Tidak ada buku yang sedang dipinjam',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionTabContent extends StatelessWidget {
  const _CollectionTabContent({
    required this.bookProvider,
    required this.books,
    required this.emptyIcon,
    required this.emptyTitle,
    this.emptyMessage,
  });

  final BookProvider bookProvider;
  final List<Book> books;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (bookProvider.status == BookStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookProvider.status == BookStatus.error) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ErrorBox(
                  message: bookProvider.error ?? 'Gagal memuat katalog.',
                  onRetry: () => context.read<BookProvider>().refresh(),
                ),
              ),
            ),
          );
        },
      );
    }

    if (books.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 48).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: EmptyState(
                  icon: emptyIcon,
                  title: emptyTitle,
                  message: emptyMessage,
                ),
              ),
            ),
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: books.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final book = books[index];
        return BookCard.list(
          book: book,
          onTap: () {
            Navigator.pushNamed(
              context,
              AppRoutes.bookDetail,
              arguments: book.id,
            );
          },
          onToggleFavorite: () {
            context.read<BookProvider>().setFavorite(book.id, !book.isFavorite);
          },
        );
      },
    );
  }
}
