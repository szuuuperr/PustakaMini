import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../core/utils/isbn_utils.dart';
import '../models/book.dart';

/// Kesalahan yang berasal dari Google Books dengan pesan siap tampil.
class BooksApiException implements Exception {
  const BooksApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service untuk mengambil informasi buku dari Google Books API.
class BooksApiService {
  BooksApiService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = (apiKey ?? ApiConfig.googleBooksApiKey).trim();

  final http.Client _client;
  final String _apiKey;

  static const String _baseUrl = 'https://www.googleapis.com/books/v1/volumes';

  static const Duration _timeout = Duration(seconds: 10);

  /// Hasil pencarian disimpan sebentar agar tombol cari/ulangi tidak memanggil
  /// API berulang kali dan menghabiskan kuota.
  static const Duration _cacheTtl = Duration(minutes: 5);

  final Map<String, _CachedBooks> _cache = {};

  bool get _hasApiKey => _apiKey.isNotEmpty;

  /// Mencari banyak buku berdasarkan judul, penulis, atau kata kunci.
  /// Digunakan untuk menampilkan daftar hasil pencarian.
  Future<List<Book>> searchBooks(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return [];
    }

    final uri = _buildUri({
      'q': trimmedQuery,
      'maxResults': '20',
      'printType': 'books',
    });

    return _fetchBooks(uri);
  }

  /// Mencari satu buku berdasarkan judul, penulis, atau kata kunci.
  /// Dipertahankan agar AddBookScreen lama tetap berfungsi.
  Future<Book?> search(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      return null;
    }

    final uri = _buildUri({
      'q': trimmedQuery,
      'maxResults': '10',
      'printType': 'books',
    });

    final books = await _fetchBooks(uri);
    return books.isEmpty ? null : books.first;
  }

  /// Mencari buku berdasarkan ISBN.
  Future<Book?> fetchByIsbn(String isbn) async {
    final normalizedIsbn = normalizeIsbn(isbn);

    if (!isValidIsbn13(normalizedIsbn)) {
      throw const FormatException('Format ISBN tidak valid.');
    }

    final uri = _buildUri({'q': 'isbn:$normalizedIsbn', 'maxResults': '1'});

    final books = await _fetchBooks(uri);
    return books.isEmpty ? null : books.first;
  }

  Uri _buildUri(Map<String, String> queryParameters) {
    final params = Map<String, String>.from(queryParameters);
    if (_hasApiKey) {
      params['key'] = _apiKey;
    }
    return Uri.parse(_baseUrl).replace(queryParameters: params);
  }

  /// Mengambil dan mengubah respons API menjadi daftar objek Book.
  Future<List<Book>> _fetchBooks(Uri uri) async {
    final cacheKey = uri.toString();
    final cached = _cache[cacheKey];

    if (cached != null &&
        DateTime.now().difference(cached.storedAt) < _cacheTtl) {
      return cached.books;
    }

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode == 200) {
        final books = _parseResponse(response.body);

        if (_cache.length >= 50) {
          _cache.clear();
        }
        _cache[cacheKey] = _CachedBooks(books, DateTime.now());

        return books;
      }

      if (response.statusCode == 400) {
        throw const BooksApiException(
          'Permintaan pencarian tidak valid. Periksa judul/ISBN.',
        );
      }

      if (response.statusCode == 429) {
        throw BooksApiException(_quotaMessage);
      }

      if (response.statusCode == 403) {
        throw BooksApiException(_forbiddenMessage(response.body));
      }

      throw BooksApiException(
        'Google Books gagal merespons (HTTP ${response.statusCode}).',
      );
    } on BooksApiException {
      rethrow;
    } on FormatException {
      rethrow;
    } on TimeoutException {
      throw const BooksApiException(
        'Google Books tidak merespons. Periksa koneksi internet.',
      );
    } catch (error) {
      throw BooksApiException('Gagal mengambil data buku: $error');
    }
  }

  List<Book> _parseResponse(String body) {
    final data = jsonDecode(body);

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Format respons Google Books tidak valid.');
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

  String get _quotaMessage {
    if (_hasApiKey) {
      return 'Kuota Google Books untuk API key ini habis atau key ditolak. '
          'Periksa kuota dan batasan key di Google Cloud Console.';
    }

    return 'Batas permintaan Google Books publik telah tercapai. '
        'Buat API key Google Books lalu jalankan aplikasi dengan '
        '--dart-define=GOOGLE_BOOKS_API_KEY=<key> (lihat README).';
  }

  String _forbiddenMessage(String body) {
    final lowerBody = body.toLowerCase();

    if (lowerBody.contains('quota') ||
        lowerBody.contains('ratelimitexceeded') ||
        lowerBody.contains('permission denied') ||
        lowerBody.contains('api key')) {
      return _quotaMessage;
    }

    return 'Akses ke Google Books ditolak (HTTP 403).';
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
    _cache.clear();
    _client.close();
  }
}

class _CachedBooks {
  const _CachedBooks(this.books, this.storedAt);

  final List<Book> books;
  final DateTime storedAt;
}
