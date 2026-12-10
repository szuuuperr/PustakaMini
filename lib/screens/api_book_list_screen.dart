import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../providers/book_provider.dart';
import 'api_book_detail_screen.dart';

class ApiBookListScreen extends StatefulWidget {
  const ApiBookListScreen({super.key});

  @override
  State<ApiBookListScreen> createState() => _ApiBookListScreenState();
}

class _ApiBookListScreenState extends State<ApiBookListScreen> {
  final TextEditingController _searchController = TextEditingController();

  Future<List<Book>>? _searchFuture;
  String _query = '';

  void _searchBooks(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      setState(() {
        _query = '';
        _searchFuture = null;
      });
      return;
    }

    setState(() {
      _query = query;
      _searchFuture = context.read<BookProvider>().searchBooksFuture(query);
    });
  }

  Future<void> _refreshBooks() async {
    if (_query.isEmpty) return;

    final future = context.read<BookProvider>().searchBooksFuture(_query);

    setState(() {
      _searchFuture = future;
    });

    await future;
  }

  void _openDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ApiBookDetailScreen(book: book)),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Cari Buku Online')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _searchBooks,
                decoration: InputDecoration(
                  hintText: 'Masukkan judul atau nama penulis',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Cari buku',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => _searchBooks(_searchController.text),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _searchFuture == null
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.menu_book_outlined, size: 64),
                          SizedBox(height: 12),
                          Text('Cari buku dari Google Books'),
                          SizedBox(height: 4),
                          Text(
                            'Masukkan judul atau nama penulis.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : FutureBuilder<List<Book>>(
                      future: _searchFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.cloud_off, size: 48),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Gagal mengambil data buku.',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${snapshot.error}',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: _refreshBooks,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Coba lagi'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final books = snapshot.data ?? [];

                        if (books.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.search_off, size: 52),
                                const SizedBox(height: 12),
                                Text(
                                  'Buku "$_query" tidak ditemukan.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _refreshBooks,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Cari ulang'),
                                ),
                              ],
                            ),
                          );
                        }

                        return RefreshIndicator(
                          onRefresh: _refreshBooks,
                          child: ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: books.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final book = books[index];

                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(10),
                                  leading: SizedBox(
                                    width: 58,
                                    height: 82,
                                    child:
                                        book.coverUrl != null &&
                                            book.coverUrl!.isNotEmpty
                                        ? Image.network(
                                            book.coverUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.menu_book,
                                                  size: 40,
                                                ),
                                          )
                                        : const Icon(Icons.menu_book, size: 40),
                                  ),
                                  title: Text(
                                    book.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      book.author,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  onTap: () => _openDetail(book),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
