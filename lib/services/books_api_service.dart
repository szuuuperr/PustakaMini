import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/utils/isbn_utils.dart';
import '../models/book.dart';

/// Service untuk mengambil informasi buku dari Google Books API.
class BooksApiService {
  BooksApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  static const Duration _timeout = Duration(seconds: 10);

  /// Mencari banyak buku berdasarkan judul, penulis, atau kata kunci.
  /// Digunakan untuk menampilkan daftar hasil pencarian.
  Future<List<Book>> searchBooks(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return [];
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': trimmedQuery,
        'maxResults': '20',
        'printType': 'books',
      },
    );

    return _fetchBooks(uri);
  }

  /// Mencari satu buku berdasarkan judul, penulis, atau kata kunci.
  /// Dipertahankan agar AddBookScreen lama tetap berfungsi.
  Future<Book?> search(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return null;
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'q': trimmedQuery,
        'maxResults': '10',
        'printType': 'books',
      },
    );

    final books = await _fetchBooks(uri);
    return books.isEmpty ? null : books.first;
  }

  /// Mencari buku berdasarkan ISBN.
  Future<Book?> fetchByIsbn(String isbn) async {
    final normalizedIsbn = normalizeIsbn(isbn);

    if (!isValidIsbn13(normalizedIsbn)) {
      throw const FormatException('Format ISBN tidak valid.');
    }

    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {'q': 'isbn:$normalizedIsbn', 'maxResults': '1'},
    );

    final books = await _fetchBooks(uri);
    return books.isEmpty ? null : books.first;
  }

  /// Mengambil dan mengubah respons API menjadi daftar objek Book.
  Future<List<Book>> _fetchBooks(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is! Map<String, dynamic>) {
          throw const FormatException(
            'Format respons Google Books tidak valid.',
          );
        }

        final items = data['items'];

        if (items == null || items is! List || items.isEmpty) {
          return [];
        }

        final books = <Book>[];

        for (final item in items) {
          if (item is! Map<String, dynamic>) {
            continue;
          }

          final book = _parseBook(item);

          if (book != null) {
            books.add(book);
          }
        }

        return books;
      }

      if (response.statusCode == 400) {
        throw Exception('Permintaan pencarian tidak valid.');
      }

      if (response.statusCode == 429) {
        throw Exception('Batas permintaan Google Books telah tercapai.');
      }

      throw Exception(
        'Google Books gagal merespons '
        '(HTTP ${response.statusCode}).',
      );
    } on FormatException {
      rethrow;
    } on Exception {
      rethrow;
    } catch (error) {
      throw Exception('Gagal mengambil data buku: $error');
    }
  }

  /// Mengubah satu item JSON Google Books menjadi model Book.
  Book? _parseBook(Map<String, dynamic> item) {
    final volumeInfo = item['volumeInfo'];

    if (volumeInfo is! Map<String, dynamic>) {
      return null;
    }

    final title = volumeInfo['title']?.toString().trim() ?? '';

    if (title.isEmpty) {
      return null;
    }

    final authors = volumeInfo['authors'];

    final author = authors is List && authors.isNotEmpty
        ? authors.join(', ')
        : 'Penulis tidak diketahui';

    String? isbn;
    final identifiers = volumeInfo['industryIdentifiers'];

    if (identifiers is List) {
      for (final identifier in identifiers) {
        if (identifier is! Map<String, dynamic>) {
          continue;
        }

        final type = identifier['type'];
        final value = identifier['identifier']?.toString();

        if (value == null) {
          continue;
        }

        if (type == 'ISBN_13') {
          isbn = normalizeIsbn(value);
          break;
        }

        if (type == 'ISBN_10' && isbn == null) {
          isbn = normalizeIsbn(value);
        }
      }
    }

    final imageLinks = volumeInfo['imageLinks'];
    String? coverUrl;

    if (imageLinks is Map<String, dynamic>) {
      coverUrl =
          imageLinks['thumbnail']?.toString() ??
          imageLinks['smallThumbnail']?.toString();

      if (coverUrl != null) {
        coverUrl = coverUrl.replaceFirst('http://', 'https://');
      }
    }

    final now = DateTime.now();

    return Book(
      id: item['id']?.toString() ?? '',
      title: title,
      author: author,
      coverUrl: coverUrl,
      isbn: isbn,
      description: volumeInfo['description']?.toString(),
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Menutup HTTP client.
  void dispose() {
    _client.close();
  }
}
