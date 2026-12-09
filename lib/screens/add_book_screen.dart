import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
// SEMENTARA: stub BookProvider & ISBN; diganti saat integrasi.
import '../dev/book_provider_stub.dart';
import '../dev/isbn_utils_stub.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/book_form.dart';
import '../widgets/error_box.dart';

/// Layar 6: Tambah buku — input manual maupun isi otomatis via Google Books / Pindai ISBN.
class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<BookFormState>();
  final _searchController = TextEditingController();

  BookProvider? _bookProvider;
  bool _isSaving = false;
  String? _lastLookupValue;
  bool _lastLookupWasIsbn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<BookProvider>().resetLookup();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bookProvider = context.read<BookProvider>();
  }

  @override
  void dispose() {
    _bookProvider?.resetLookup(notify: false);
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _searchByKeyword() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _showSnackBar('Masukkan judul, penulis, atau ISBN terlebih dahulu.');
      return;
    }

    _lastLookupValue = query;
    _lastLookupWasIsbn = false;

    final provider = context.read<BookProvider>();
    try {
      await provider.search(query);
    } catch (_) {
      if (mounted) {
        _showSnackBar('Gagal mencari buku. Coba lagi.');
      }
      return;
    }

    if (!mounted) return;
    if (provider.lookupStatus == LookupStatus.success &&
        provider.lookupResult != null) {
      _formKey.currentState?.fillFrom(provider.lookupResult!);
    }
  }

  Future<void> _scanIsbn() async {
    final result = await Navigator.pushNamed(context, AppRoutes.bookScan);
    if (!mounted || result is! String || result.trim().isEmpty) {
      return;
    }

    final isbn = normalizeIsbn(result);
    _lastLookupValue = isbn;
    _lastLookupWasIsbn = true;

    final provider = context.read<BookProvider>();
    try {
      await provider.fetchByIsbn(isbn);
    } catch (_) {
      if (mounted) {
        _showSnackBar('Gagal mengambil data ISBN. Coba lagi.');
      }
      return;
    }

    if (!mounted) return;
    if (provider.lookupStatus == LookupStatus.success &&
        provider.lookupResult != null) {
      _formKey.currentState?.fillFrom(provider.lookupResult!);
      _formKey.currentState?.setIsbnIfEmpty(isbn);
    } else if (provider.lookupStatus == LookupStatus.notFound) {
      _formKey.currentState?.setIsbnIfEmpty(isbn);
    }
  }

  Future<void> _retryLastLookup() async {
    final value = _lastLookupValue;
    if (value == null || value.isEmpty) return;

    final provider = context.read<BookProvider>();
    try {
      if (_lastLookupWasIsbn) {
        await provider.fetchByIsbn(value);
      } else {
        await provider.search(value);
      }
    } catch (_) {
      if (mounted) {
        _showSnackBar('Gagal mencari buku. Coba lagi.');
      }
      return;
    }

    if (!mounted) return;
    if (provider.lookupStatus == LookupStatus.success &&
        provider.lookupResult != null) {
      _formKey.currentState?.fillFrom(provider.lookupResult!);
      if (_lastLookupWasIsbn) {
        _formKey.currentState?.setIsbnIfEmpty(value);
      }
    } else if (_lastLookupWasIsbn &&
        provider.lookupStatus == LookupStatus.notFound) {
      _formKey.currentState?.setIsbnIfEmpty(value);
    }
  }

  Future<void> _save() async {
    final book = _formKey.currentState?.validateAndBuild();
    if (book == null) return;

    final provider = context.read<BookProvider>();
    if (book.isbn != null && provider.hasIsbn(book.isbn!)) {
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
      await provider.add(book);
      if (!mounted) return;
      Navigator.pop(context);
      _showSnackBar('Buku disimpan');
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
    final provider = context.watch<BookProvider>();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLookupLoading = provider.lookupStatus == LookupStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Buku baru')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: colorScheme.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'ISI OTOMATIS DARI GOOGLE BOOKS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.4,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            enabled: !isLookupLoading && !_isSaving,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              hintText: 'Judul, penulis, atau ISBN',
                            ),
                            onSubmitted: (_) {
                              if (!isLookupLoading && !_isSaving) {
                                _searchByKeyword();
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                          ),
                          onPressed: isLookupLoading || _isSaving
                              ? null
                              : _searchByKeyword,
                          child: isLookupLoading
                              ? SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                              : const Text('Cari'),
                        ),
                      ],
                    ),
                    if (isLookupLoading) ...[
                      const SizedBox(height: 16),
                      _LoadingBars(color: colorScheme.outline),
                    ] else if (provider.lookupStatus == LookupStatus.error) ...[
                      const SizedBox(height: 16),
                      ErrorBox(
                        title: 'Gagal terhubung',
                        message:
                            provider.lookupError ??
                            'Gagal terhubung. Periksa koneksi internet.',
                        onRetry: _retryLastLookup,
                      ),
                    ] else if (provider.lookupStatus ==
                        LookupStatus.notFound) ...[
                      const SizedBox(height: 16),
                      ErrorBox(
                        title: _lastLookupWasIsbn
                            ? 'ISBN tidak ditemukan'
                            : 'Buku tidak ditemukan',
                        message:
                            'Kode ${_lastLookupValue ?? ''} tidak ada di Google Books. Coba ISBN lain atau isi form secara manual.',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: isLookupLoading || _isSaving ? null : _scanIsbn,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Pindai ISBN'),
              ),
              const SizedBox(height: 24),
              BookForm(key: _formKey),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: isLookupLoading || _isSaving ? null : _save,
                child: _isSaving
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : const Text('Simpan ke katalog'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingBars extends StatelessWidget {
  const _LoadingBars({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FractionallySizedBox(
          widthFactor: 0.9,
          child: Container(height: 10, color: color),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: 0.65,
          child: Container(height: 10, color: color),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: 0.45,
          child: Container(height: 10, color: color),
        ),
      ],
    );
  }
}
