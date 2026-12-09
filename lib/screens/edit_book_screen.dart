import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// SEMENTARA: stub Book & BookProvider; diganti saat integrasi.
import '../dev/book_provider_stub.dart';
import '../dev/book_stub.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/book_form.dart';
import '../widgets/cover_image.dart';

/// Layar 8: Edit buku — memperbarui data buku yang sudah ada di katalog.
class EditBookScreen extends StatefulWidget {
  const EditBookScreen({super.key, required this.book});

  final Book book;

  @override
  State<EditBookScreen> createState() => _EditBookScreenState();
}

class _EditBookScreenState extends State<EditBookScreen> {
  final _formKey = GlobalKey<BookFormState>();
  bool _isSaving = false;

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final updatedBook = _formKey.currentState?.validateAndBuild();
    if (updatedBook == null) return;

    final provider = context.read<BookProvider>();
    if (updatedBook.isbn != null &&
        provider.hasIsbn(updatedBook.isbn!, excludeId: widget.book.id)) {
      final proceed = await showConfirmDialog(
        context,
        title: 'ISBN sudah ada',
        message: 'Buku dengan ISBN ini sudah ada di katalogmu. Tetap simpan?',
        confirmLabel: 'Tetap simpan',
      );
      if (!mounted || !proceed) return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await provider.update(updatedBook);
      if (!mounted) return;
      Navigator.pop(context, updatedBook);
      _showSnackBar('Perubahan disimpan');
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Gagal menyimpan. Coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit buku')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CoverImage(book: widget.book, width: 52),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Ganti URL sampul untuk mengubah gambar.',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              BookForm(key: _formKey, initial: widget.book),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : const Text('Simpan perubahan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
