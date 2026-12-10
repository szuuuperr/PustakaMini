import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/book_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_box.dart';

/// Layar Beranda / Rak Buku.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    _searchController = TextEditingController(
      text: context.read<BookProvider>().query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _syncLabel(SyncState state) {
    return switch (state) {
      SyncState.synced => 'tersinkron',
      SyncState.pending => 'menunggu sinkron',
      SyncState.offline => 'mode offline',
    };
  }

  void _openDetail(Book book) {
    Navigator.pushNamed(context, AppRoutes.bookDetail, arguments: book.id);
  }

  void _openOnlineSearch() {
    Navigator.pushNamed(context, AppRoutes.apiBookList);
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    final settings = context.watch<SettingsProvider>();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final isGrid = settings.catalogView == CatalogView.grid;
    final books = bookProvider.books;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              tooltip: 'Buka menu',
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        actions: [
          IconButton(
            icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
            tooltip: isGrid ? 'Tampilan daftar' : 'Tampilan grid',
            onPressed: () {
              context.read<SettingsProvider>().setCatalogView(
                isGrid ? CatalogView.list : CatalogView.grid,
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.bookAdd);
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah buku'),
      ),
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, _) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'PUSTAKA MINI',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rak buku',
                        style: textTheme.headlineLarge?.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 16),

                      // Pencarian katalog buku lokal.
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'Cari judul atau penulis',
                          suffixIcon: bookProvider.query.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Hapus pencarian',
                                  icon: const Icon(Icons.close),
                                  onPressed: () {
                                    _searchController.clear();
                                    context.read<BookProvider>().setQuery('');
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) {
                          context.read<BookProvider>().setQuery(value);
                        },
                      ),

                      const SizedBox(height: 12),

                      // Tombol menuju pencarian Google Books API.
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _openOnlineSearch,
                          icon: const Icon(Icons.travel_explore),
                          label: const Text('Cari Buku Online'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${books.length} buku · '
                              '${_syncLabel(bookProvider.syncState)}',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(44, 44),
                              foregroundColor: bookProvider.favoritesOnly
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            onPressed: () {
                              context.read<BookProvider>().setFavoritesOnly(
                                !bookProvider.favoritesOnly,
                              );
                            },
                            icon: Icon(
                              bookProvider.favoritesOnly
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                            label: const Text('Favorit saja'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),
                      const Divider(),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: _buildBody(context, bookProvider, books, isGrid),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BookProvider bookProvider,
    List<Book> books,
    bool isGrid,
  ) {
    if (bookProvider.status == BookStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookProvider.status == BookStatus.error) {
      return _CenteredScrollBody(
        child: ErrorBox(
          message: bookProvider.error ?? 'Gagal memuat katalog.',
          onRetry: () {
            context.read<BookProvider>().refresh();
          },
        ),
      );
    }

    if (books.isEmpty) {
      final trimmedQuery = bookProvider.query.trim();
      final Widget empty;

      if (trimmedQuery.isNotEmpty) {
        empty = EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ada hasil untuk “$trimmedQuery”',
        );
      } else if (bookProvider.favoritesOnly) {
        empty = const EmptyState(
          icon: Icons.favorite_border,
          title: 'Belum ada buku favorit',
        );
      } else {
        empty = EmptyState(
          icon: Icons.menu_book_outlined,
          title: 'Belum ada buku',
          message: 'Tambahkan buku pertamamu ke katalog.',
          actionLabel: 'Tambah buku',
          onAction: () {
            Navigator.pushNamed(context, AppRoutes.bookAdd);
          },
        );
      }

      return _CenteredScrollBody(child: empty);
    }

    if (isGrid) {
      final screenWidth = MediaQuery.sizeOf(context).width;
      final textScale = MediaQuery.textScalerOf(context).scale(1);

      final n = (screenWidth / 180).floor().clamp(2, 4);
      final cellWidth = (screenWidth - 48 - (n - 1) * 16) / n;
      final mainAxisExtent = cellWidth * 1.5 + 128 * textScale;

      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 96),
        itemCount: books.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: n,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: mainAxisExtent,
        ),
        itemBuilder: (context, index) {
          final book = books[index];

          return BookCard.grid(
            book: book,
            onTap: () => _openDetail(book),
            onToggleFavorite: () {
              context.read<BookProvider>().setFavorite(
                book.id,
                !book.isFavorite,
              );
            },
          );
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
      itemCount: books.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final book = books[index];

        return BookCard.list(
          book: book,
          onTap: () => _openDetail(book),
          onToggleFavorite: () {
            context.read<BookProvider>().setFavorite(book.id, !book.isFavorite);
          },
        );
      },
    );
  }
}

/// Widget untuk menempatkan empty state atau error di tengah halaman.
class _CenteredScrollBody extends StatelessWidget {
  const _CenteredScrollBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 120).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Center(child: child),
          ),
        );
      },
    );
  }
}
