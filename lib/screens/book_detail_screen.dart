import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
// SEMENTARA: stub Book & BookProvider; diganti saat integrasi.
import '../dev/book_provider_stub.dart';
import '../dev/book_stub.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/cover_image.dart';

/// Layar 7: Detail buku — menampilkan sampul, informasi lengkap, status pinjam/favorit, Edit, dan Hapus.
class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _isDeleting = false;
  bool _isTogglingStatus = false;
  bool _poppedMissing = false;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setBorrowed(Book book, bool isBorrowed) async {
    if (book.isBorrowed == isBorrowed) return;
    setState(() {
      _isTogglingStatus = true;
    });
    try {
      await context.read<BookProvider>().setBorrowed(book.id, isBorrowed);
    } catch (_) {
      if (mounted) {
        _showSnackBar('Gagal memperbarui status. Coba lagi.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTogglingStatus = false;
        });
      }
    }
  }

  Future<void> _openEdit(Book book) async {
    await Navigator.pushNamed(context, AppRoutes.bookEdit, arguments: book);
  }

  Future<void> _confirmDelete(Book book) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus buku?',
      message:
          '“${book.title}” akan dihapus dari katalog dan tidak bisa dikembalikan.',
      confirmLabel: 'Hapus',
    );
    if (!mounted || !confirmed) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await context.read<BookProvider>().delete(book.id);
      if (!mounted) return;
      Navigator.pop(context);
      _showSnackBar('Buku dihapus');
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
      });
      _showSnackBar('Gagal menghapus. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watch<BookProvider>().byId(widget.bookId);

    if (book == null) {
      if (!_isDeleting && !_poppedMissing) {
        _poppedMissing = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final hasDescription = book.description?.trim().isNotEmpty ?? false;
    final hasNotes = book.notes?.trim().isNotEmpty ?? false;
    final hasIsbn = book.isbn?.trim().isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final textScale = MediaQuery.textScalerOf(context)
                            .scale(1);
                        final stackHeader =
                            constraints.maxWidth < 340 || textScale > 1.4;
                        final metadata = _BookHeaderMeta(
                          book: book,
                          hasIsbn: hasIsbn,
                        );

                        if (stackHeader) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CoverImage(book: book, width: 132),
                              const SizedBox(height: 16),
                              metadata,
                            ],
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CoverImage(book: book, width: 132),
                            const SizedBox(width: 20),
                            Expanded(child: metadata),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: SegmentedButton<bool>(
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment<bool>(
                                  value: false,
                                  label: Text('Tersedia'),
                                ),
                                ButtonSegment<bool>(
                                  value: true,
                                  label: Text('Dipinjam'),
                                ),
                              ],
                              selected: {book.isBorrowed},
                              onSelectionChanged: _isTogglingStatus
                                  ? null
                                  : (selection) =>
                                        _setBorrowed(book, selection.first),
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton.outlined(
                            constraints: const BoxConstraints.tightFor(
                              width: 44,
                              height: 44,
                            ),
                            style: IconButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                              side: BorderSide(color: colorScheme.outline),
                            ),
                            tooltip: book.isFavorite
                                ? 'Hapus dari favorit'
                                : 'Tambah ke favorit',
                            onPressed: () {
                              context.read<BookProvider>().setFavorite(
                                book.id,
                                !book.isFavorite,
                              );
                            },
                            icon: Icon(
                              book.isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: book.isFavorite
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 24),
                    Text(
                      'RINGKASAN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hasDescription
                          ? book.description!
                          : 'Belum ada ringkasan.',
                      style: textTheme.bodyLarge?.copyWith(
                        color: hasDescription
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (hasNotes) ...[
                      const SizedBox(height: 24),
                      Text(
                        'CATATAN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(book.notes!, style: textTheme.bodyLarge),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isDeleting ? null : () => _openEdit(book),
                      child: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.primary,
                        side: BorderSide(color: colorScheme.primary),
                      ),
                      onPressed: _isDeleting
                          ? null
                          : () => _confirmDelete(book),
                      child: _isDeleting
                          ? SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colorScheme.primary,
                              ),
                            )
                          : const Text('Hapus'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookHeaderMeta extends StatelessWidget {
  const _BookHeaderMeta({required this.book, required this.hasIsbn});

  final Book book;
  final bool hasIsbn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          book.title,
          style: textTheme.headlineLarge,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        Text(
          book.author,
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 18,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        if (hasIsbn) ...[
          const SizedBox(height: 8),
          Text(
            'ISBN ${book.isbn}',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
