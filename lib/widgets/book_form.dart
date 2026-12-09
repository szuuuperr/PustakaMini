import 'package:flutter/material.dart';

// SEMENTARA: stub Book, validator, & ISBN; diganti saat integrasi.
import '../dev/book_stub.dart';
import '../dev/isbn_utils_stub.dart';
import '../dev/validators_stub.dart';

/// Formulir data buku yang dipakai bersama oleh layar Tambah dan Edit.
class BookForm extends StatefulWidget {
  const BookForm({super.key, this.initial});

  final Book? initial;

  @override
  State<BookForm> createState() => BookFormState();
}

class BookFormState extends State<BookForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _isbnController;
  late final TextEditingController _coverUrlController;
  late final TextEditingController _notesController;
  String? _description;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _titleController = TextEditingController(text: initial?.title ?? '');
    _authorController = TextEditingController(text: initial?.author ?? '');
    _isbnController = TextEditingController(text: initial?.isbn ?? '');
    _coverUrlController = TextEditingController(text: initial?.coverUrl ?? '');
    _notesController = TextEditingController(text: initial?.notes ?? '');
    _description = initial?.description;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _coverUrlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Mengisi seluruh field formulir dari hasil pencarian [book] dan menyimpan deskripsi.
  void fillFrom(Book book) {
    _titleController.text = book.title;
    _authorController.text = book.author;
    _isbnController.text = book.isbn ?? '';
    _coverUrlController.text = book.coverUrl ?? '';
    _notesController.text = book.notes ?? '';
    _description = book.description;
  }

  /// Mengisi field ISBN jika saat ini masih kosong.
  void setIsbnIfEmpty(String isbn) {
    if (_isbnController.text.trim().isEmpty) {
      _isbnController.text = isbn;
    }
  }

  /// Memvalidasi formulir dan mengembalikan objek [Book], atau `null` bila tidak valid.
  Book? validateAndBuild() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return null;
    }

    final rawIsbn = _isbnController.text.trim();
    final normalizedIsbn = rawIsbn.isEmpty ? null : normalizeIsbn(rawIsbn);
    final rawCover = _coverUrlController.text.trim();
    final rawNotes = _notesController.text.trim();
    final now = DateTime.now();

    return Book(
      id: widget.initial?.id ?? '',
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      isbn: normalizedIsbn,
      coverUrl: rawCover.isEmpty ? null : rawCover,
      description: _description,
      notes: rawNotes.isEmpty ? null : rawNotes,
      isBorrowed: widget.initial?.isBorrowed ?? false,
      isFavorite: widget.initial?.isFavorite ?? false,
      createdAt: widget.initial?.createdAt ?? now,
      updatedAt: now,
    );
  }

  String? _validateIsbn(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final normalized = normalizeIsbn(trimmed);
    if (!isValidIsbn13(normalized)) {
      return 'ISBN tidak valid';
    }
    return null;
  }

  String? _validateCoverUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    if (!trimmed.startsWith('https://')) {
      return 'URL sampul harus diawali https://';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _titleController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'JUDUL*'),
            validator: (value) => validateRequired(value, 'Judul'),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _authorController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'PENULIS*'),
            validator: (value) => validateRequired(value, 'Penulis'),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _isbnController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'ISBN'),
            validator: _validateIsbn,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _coverUrlController,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'URL SAMPUL'),
            validator: _validateCoverUrl,
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _notesController,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.multiline,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(labelText: 'CATATAN'),
          ),
        ],
      ),
    );
  }
}
