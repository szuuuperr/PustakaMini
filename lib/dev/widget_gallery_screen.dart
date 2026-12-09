// SEMENTARA: dihapus saat integrasi dengan models/book.dart (Orang 2).

import 'package:flutter/material.dart';

import '../widgets/book_card.dart';
import '../widgets/cover_image.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_box.dart';
import '../widgets/status_chip.dart';
import 'book_stub.dart';
import 'fake_books.dart';

/// Layar uji sementara untuk memeriksa seluruh widget dasar di tema terang/gelap
/// serta berbagai ukuran teks tanpa menunggu layar sebenarnya.
class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  late List<Book> _books;
  double _textScale = 1.0;

  @override
  void initState() {
    super.initState();
    _books = buildFakeBooks();
  }

  void _toggleFavorite(String id) {
    setState(() {
      _books = _books
          .map(
            (book) => book.id == id
                ? book.copyWith(isFavorite: !book.isFavorite)
                : book,
          )
          .toList();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Galeri widget (sementara)')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
              child: Row(
                children: [
                  Text(
                    'Ukuran teks (${_textScale.toStringAsFixed(1)}×)',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Expanded(
                    child: Slider(
                      value: _textScale,
                      min: 1.0,
                      max: 2.0,
                      divisions: 10,
                      label: '${_textScale.toStringAsFixed(1)}×',
                      onChanged: (value) {
                        setState(() {
                          _textScale = value;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: MediaQuery(
                data: mediaQuery.copyWith(
                  textScaler: TextScaler.linear(_textScale),
                ),
                child: Builder(
                  builder: (scaledContext) {
                    final effectiveScale = MediaQuery.textScalerOf(
                      scaledContext,
                    ).scale(1.0);

                    return ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        _SectionKicker(
                          title: 'COVERIMAGE',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          crossAxisAlignment: WrapCrossAlignment.end,
                          children: [
                            CoverImage(book: _books[0], width: 56),
                            CoverImage(book: _books[3], width: 104),
                            CoverImage(book: _books[4], width: 132),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _SectionKicker(
                          title: 'STATUSCHIP',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        const Wrap(
                          spacing: 24,
                          runSpacing: 8,
                          children: [
                            StatusChip(isBorrowed: false),
                            StatusChip(isBorrowed: true),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _SectionKicker(
                          title: 'BOOKCARD.LIST',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < _books.length; i++) ...[
                          BookCard.list(
                            book: _books[i],
                            onTap: () => _showSnackBar(_books[i].title),
                            onToggleFavorite: () =>
                                _toggleFavorite(_books[i].id),
                          ),
                          if (i < _books.length - 1) const Divider(),
                        ],
                        const SizedBox(height: 28),
                        _SectionKicker(
                          title: 'BOOKCARD.GRID',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final screenWidth = MediaQuery.sizeOf(scaledContext)
                                .width;
                            final n = (screenWidth / 180).floor().clamp(2, 4);
                            final cellWidth =
                                (screenWidth - 48 - (n - 1) * 16) / n;
                            final mainAxisExtent =
                                cellWidth * 1.5 + 128 * effectiveScale;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _books.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: n,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    mainAxisExtent: mainAxisExtent,
                                  ),
                              itemBuilder: (context, index) {
                                final book = _books[index];
                                return BookCard.grid(
                                  book: book,
                                  onTap: () => _showSnackBar(book.title),
                                  onToggleFavorite: () =>
                                      _toggleFavorite(book.id),
                                );
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 28),
                        _SectionKicker(
                          title: 'EMPTYSTATE',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        EmptyState(
                          icon: Icons.menu_book_outlined,
                          title: 'Belum ada buku',
                          message: 'Tambahkan buku pertama ke rak pribadimu atau cari melalui Google Books.',
                          actionLabel: 'Tambah buku',
                          onAction: () =>
                              _showSnackBar('Aksi EmptyState ditekan'),
                        ),
                        const Divider(),
                        const EmptyState(
                          icon: Icons.favorite_border,
                          title: 'Belum ada favorit',
                          message: 'Ketuk ikon hati pada sebuah buku untuk menyimpannya di sini.',
                        ),
                        const SizedBox(height: 28),
                        _SectionKicker(
                          title: 'ERRORBOX',
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        ErrorBox(
                          message: 'Tidak dapat mengambil data dari server. Periksa koneksi internet lalu coba lagi.',
                          onRetry: () => _showSnackBar('Coba lagi ditekan'),
                        ),
                        const SizedBox(height: 16),
                        const ErrorBox(
                          message: 'Katalog tidak dapat disinkronkan untuk sementara waktu.',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionKicker extends StatelessWidget {
  const _SectionKicker({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.4,
        color: color,
      ),
    );
  }
}
