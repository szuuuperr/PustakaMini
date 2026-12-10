import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/isbn_utils.dart';
import '../models/book.dart';
import '../repositories/book_repository.dart';
import '../services/books_api_service.dart';

enum BookStatus { loading, ready, error }

enum SyncState { synced, pending, offline }

enum LookupStatus { idle, loading, error, notFound, success }

class BookProvider extends ChangeNotifier {
  BookProvider({BookRepository? repository, BooksApiService? booksApiService})
    : _repository = repository ?? BookRepository(),
      _booksApiService = booksApiService ?? BooksApiService();

  final BookRepository _repository;
  final BooksApiService _booksApiService;

  String? _userUid;

  BookStatus _status = BookStatus.loading;
  String? _error;

  SyncState _syncState = SyncState.synced;

  String _query = '';
  bool _favoritesOnly = false;

  List<Book> _books = [];

  LookupStatus _lookupStatus = LookupStatus.idle;
  Book? _lookupResult;
  String? _lookupError;

  bool _failNextLoad = false;
  bool _failNextWrite = false;
  bool _disposed = false;

  // Versi request dipisahkan agar pencarian API dan refresh
  // katalog tidak saling membatalkan.
  int _lookupRequestVersion = 0;
  int _refreshRequestVersion = 0;

  BookStatus get status => _status;
  String? get error => _error;
  SyncState get syncState => _syncState;

  String get query => _query;
  bool get favoritesOnly => _favoritesOnly;

  LookupStatus get lookupStatus => _lookupStatus;
  Book? get lookupResult => _lookupResult;
  String? get lookupError => _lookupError;

  List<Book> get books {
    final normalizedQuery = _query.trim().toLowerCase();

    return _books.where((book) {
      if (_favoritesOnly && !book.isFavorite) {
        return false;
      }

      if (normalizedQuery.isNotEmpty) {
        final matchesTitle = book.title.toLowerCase().contains(normalizedQuery);

        final matchesAuthor = book.author.toLowerCase().contains(
          normalizedQuery,
        );

        if (!matchesTitle && !matchesAuthor) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Book> get favorites => _books.where((book) => book.isFavorite).toList();

  List<Book> get borrowed => _books.where((book) => book.isBorrowed).toList();

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // ============================================================
  // AUTENTIKASI / UID PENGGUNA
  // ============================================================

  Future<void> setUser(String? uid) async {
    if (_userUid == uid) return;

    // Batalkan request milik pengguna sebelumnya.
    _refreshRequestVersion++;
    _lookupRequestVersion++;

    _userUid = uid;

    _books = [];
    _query = '';
    _favoritesOnly = false;
    _error = null;

    resetLookup(notify: false);

    if (uid == null || uid.isEmpty) {
      _status = BookStatus.ready;
      _syncState = SyncState.synced;
      _notifySafely();
      return;
    }

    await refresh();
  }

  // ============================================================
  // FILTER DAN PENCARIAN KATALOG
  // ============================================================

  void setQuery(String value) {
    if (_query == value) return;

    _query = value;
    _notifySafely();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;

    _favoritesOnly = value;
    _notifySafely();
  }

  Book? byId(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }

    return null;
  }

  bool hasIsbn(String isbn, {String? excludeId}) {
    final target = normalizeIsbn(isbn);

    if (target.isEmpty) return false;

    return _books.any((book) {
      if (book.id == excludeId) return false;

      final existingIsbn = book.isbn;

      if (existingIsbn == null || existingIsbn.isEmpty) {
        return false;
      }

      return normalizeIsbn(existingIsbn) == target;
    });
  }

  // ============================================================
  // CRUD BUKU
  // ============================================================

  Future<void> add(Book book) async {
    _ensureUser();
    _simulateWriteFailure();

    final uid = _userUid!;
    final now = DateTime.now();

    final newBook = book.copyWith(
      id: book.id.trim().isEmpty
          ? now.microsecondsSinceEpoch.toString()
          : book.id,
      createdAt: now,
      updatedAt: now,
    );

    final synced = await _repository.addBook(uid, newBook);

    if (_disposed || uid != _userUid) return;

    _books = [newBook, ..._books.where((item) => item.id != newBook.id)];

    await _updateSyncState(uid, synced);
    _notifySafely();
  }

  Future<void> update(Book book) async {
    _ensureUser();
    _simulateWriteFailure();

    final uid = _userUid!;
    final updatedBook = book.copyWith(updatedAt: DateTime.now());

    final synced = await _repository.updateBook(uid, updatedBook);

    if (_disposed || uid != _userUid) return;

    _replaceBook(updatedBook);

    await _updateSyncState(uid, synced);
    _notifySafely();
  }

  Future<void> delete(String id) async {
    _ensureUser();
    _simulateWriteFailure();

    final uid = _userUid!;

    final synced = await _repository.deleteBook(uid, id);

    if (_disposed || uid != _userUid) return;

    _books = _books.where((book) => book.id != id).toList();

    await _updateSyncState(uid, synced);
    _notifySafely();
  }

  void setFavorite(String id, bool value) {
    unawaited(_setFavorite(id, value));
  }

  Future<void> _setFavorite(String id, bool value) async {
    try {
      _ensureUser();
      _simulateWriteFailure();

      final uid = _userUid!;
      final current = byId(id);

      if (current == null) return;

      final updated = current.copyWith(
        isFavorite: value,
        updatedAt: DateTime.now(),
      );

      final synced = await _repository.setFavorite(uid, id, value);

      if (_disposed || uid != _userUid) return;

      _replaceBook(updated);

      await _updateSyncState(uid, synced);
      _notifySafely();
    } catch (error) {
      if (_disposed) return;

      _error = error.toString();
      _notifySafely();
    }
  }

  Future<void> setBorrowed(String id, bool value) async {
    _ensureUser();
    _simulateWriteFailure();

    final uid = _userUid!;
    final current = byId(id);

    if (current == null) return;

    final updated = current.copyWith(
      isBorrowed: value,
      updatedAt: DateTime.now(),
    );

    final synced = await _repository.setBorrowed(uid, id, value);

    if (_disposed || uid != _userUid) return;

    _replaceBook(updated);

    await _updateSyncState(uid, synced);
    _notifySafely();
  }

  void _replaceBook(Book updatedBook) {
    final index = _books.indexWhere((book) => book.id == updatedBook.id);

    if (index == -1) return;

    final updatedBooks = List<Book>.from(_books);
    updatedBooks[index] = updatedBook;
    _books = updatedBooks;
  }

  // ============================================================
  // GOOGLE BOOKS API
  // ============================================================

  void resetLookup({bool notify = true}) {
    // Membatalkan hasil pencarian sebelumnya.
    _lookupRequestVersion++;

    _lookupStatus = LookupStatus.idle;
    _lookupResult = null;
    _lookupError = null;

    if (notify) {
      _notifySafely();
    }
  }

  // Pencarian Google Books melalui Provider.
  // Digunakan untuk alur pencarian yang sudah ada.
  Future<void> search(String query) async {
    await _performLookup(() => _booksApiService.search(query));
  }

  // Pencarian Google Books untuk FutureBuilder.
  // Mengembalikan Future<Book?> agar hasilnya dapat
  // ditangani langsung oleh widget FutureBuilder.
  Future<Book?> searchBookFuture(String query) {
    return _booksApiService.search(query);
  }

  // Pencarian banyak buku untuk halaman daftar API.
  // Mengembalikan Future<List<Book>> untuk FutureBuilder.
  Future<List<Book>> searchBooksFuture(String query) {
    return _booksApiService.searchBooks(query);
  }

  // Pencarian buku berdasarkan ISBN.
  Future<void> fetchByIsbn(String isbn) async {
    await _performLookup(() => _booksApiService.fetchByIsbn(isbn));
  }

  Future<void> _performLookup(Future<Book?> Function() request) async {
    final version = ++_lookupRequestVersion;

    _lookupStatus = LookupStatus.loading;
    _lookupResult = null;
    _lookupError = null;

    _notifySafely();

    try {
      final result = await request();

      if (_disposed || version != _lookupRequestVersion) {
        return;
      }

      if (result == null) {
        _lookupStatus = LookupStatus.notFound;
        _lookupResult = null;
      } else {
        _lookupStatus = LookupStatus.success;
        _lookupResult = result;
      }
    } catch (error) {
      if (_disposed || version != _lookupRequestVersion) {
        return;
      }

      _lookupStatus = LookupStatus.error;
      _lookupError = error.toString();
    }

    _notifySafely();
  }

  // ============================================================
  // REFRESH DAN SINKRONISASI
  // ============================================================

  Future<void> refresh() async {
    final uid = _userUid;

    if (uid == null || uid.isEmpty || _disposed) {
      _status = BookStatus.ready;
      _notifySafely();
      return;
    }

    final version = ++_refreshRequestVersion;

    _status = BookStatus.loading;
    _error = null;

    _notifySafely();

    try {
      if (_failNextLoad) {
        _failNextLoad = false;
        throw Exception('Simulasi kegagalan memuat katalog.');
      }

      // Tampilkan cache lokal terlebih dahulu.
      final cachedBooks = await _repository.getCachedBooks(uid);

      if (_disposed || version != _refreshRequestVersion) {
        return;
      }

      _books = cachedBooks;
      _status = BookStatus.ready;

      _notifySafely();

      // Selanjutnya sinkronkan dengan Firestore.
      final syncedBooks = await _repository.syncBooks(uid);

      if (_disposed || version != _refreshRequestVersion) {
        return;
      }

      _books = syncedBooks;

      final hasPending = await _repository.hasPendingChanges(uid);

      if (_disposed || version != _refreshRequestVersion) {
        return;
      }

      _syncState = hasPending ? SyncState.pending : SyncState.synced;

      _status = BookStatus.ready;
      _error = null;
    } catch (error) {
      if (_disposed || version != _refreshRequestVersion) {
        return;
      }

      _status = _books.isEmpty ? BookStatus.error : BookStatus.ready;

      _syncState = SyncState.offline;

      _error = _books.isEmpty
          ? 'Tidak dapat memuat katalog. Periksa koneksi internet.'
          : null;
    }

    _notifySafely();
  }

  Future<void> _updateSyncState(String uid, bool synced) async {
    if (_disposed || uid != _userUid) return;

    final hasPending = await _repository.hasPendingChanges(uid);

    if (_disposed || uid != _userUid) return;

    if (hasPending) {
      _syncState = synced ? SyncState.pending : SyncState.offline;
    } else {
      _syncState = SyncState.synced;
    }
  }

  // ============================================================
  // VALIDASI DAN UTILITAS
  // ============================================================

  void _ensureUser() {
    if (_userUid == null || _userUid!.isEmpty) {
      throw Exception('Pengguna belum login.');
    }
  }

  void _simulateWriteFailure() {
    if (_failNextWrite) {
      _failNextWrite = false;
      throw Exception('Gagal menyimpan buku (simulasi).');
    }
  }

  // ============================================================
  // DEBUG PANEL
  // ============================================================

  void debugFailNextLoad() {
    _failNextLoad = true;
  }

  void debugFailNextWrite() {
    _failNextWrite = true;
  }

  void debugClear() {
    _books = [];
    _status = BookStatus.ready;
    _error = null;
    _notifySafely();
  }

  void debugRestore() {
    unawaited(refresh());
  }

  void debugSetSync(SyncState value) {
    _syncState = value;
    _notifySafely();
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _disposed = true;

    // Membatalkan seluruh request yang masih berjalan.
    _lookupRequestVersion++;
    _refreshRequestVersion++;

    _booksApiService.dispose();

    super.dispose();
  }
}
