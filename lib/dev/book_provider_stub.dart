// SEMENTARA: dihapus saat integrasi; diganti kelas/fungsi asli (Orang 2/3).

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'book_stub.dart';
import 'fake_books.dart';
import 'isbn_utils_stub.dart';

/// Status pemuatan data katalog buku.
enum BookStatus { loading, ready, error }

/// Status sinkronisasi katalog antara SQLite lokal dan Firestore.
enum SyncState { synced, pending, offline }

/// Status pencarian buku dari Google Books (simulasi).
enum LookupStatus { idle, loading, error, notFound, success }

/// Provider katalog buku sementara untuk menguji Beranda, Koleksi, CRUD, dan Panel Uji.
class BookProvider extends ChangeNotifier {
  BookProvider() {
    _scheduleLoad(const Duration(milliseconds: 900), isInitial: true);
  }

  BookStatus _status = BookStatus.loading;
  String? _error;
  SyncState _syncState = SyncState.synced;
  String _query = '';
  bool _favoritesOnly = false;
  List<Book> _books = const [];
  bool _failNextLoad = false;
  bool _failNextWrite = false;
  bool _hasInitialData = false;
  bool _disposed = false;
  int _nextId = 1;
  Timer? _loadTimer;
  Timer? _lookupTimer;
  Completer<void>? _pendingRefresh;
  Completer<void>? _pendingLookup;

  LookupStatus _lookupStatus = LookupStatus.idle;
  Book? _lookupResult;
  String? _lookupError;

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
        final inTitle = book.title.toLowerCase().contains(normalizedQuery);
        final inAuthor = book.author.toLowerCase().contains(normalizedQuery);
        if (!inTitle && !inAuthor) {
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
      final existing = book.isbn;
      if (existing == null || existing.trim().isEmpty) return false;
      return normalizeIsbn(existing) == target;
    });
  }

  void setFavorite(String id, bool value) {
    final index = _books.indexWhere((book) => book.id == id);
    if (index == -1) return;

    final updated = List<Book>.from(_books);
    updated[index] = updated[index].copyWith(
      isFavorite: value,
      updatedAt: DateTime.now(),
    );
    _books = updated;
    _notifySafely();
  }

  Future<void> setBorrowed(String id, bool value) async {
    await _simulateWriteDelay();
    if (_disposed) return;

    final index = _books.indexWhere((book) => book.id == id);
    if (index == -1) return;

    final updated = List<Book>.from(_books);
    updated[index] = updated[index].copyWith(
      isBorrowed: value,
      updatedAt: DateTime.now(),
    );
    _books = updated;
    _notifySafely();
  }

  Future<void> add(Book book) async {
    await _simulateWriteDelay();
    if (_disposed) return;

    final now = DateTime.now();
    final created = book.copyWith(
      id: 'stub-book-${_nextId++}',
      createdAt: now,
      updatedAt: now,
    );
    _books = [created, ..._books];
    _notifySafely();
  }

  Future<void> update(Book book) async {
    await _simulateWriteDelay();
    if (_disposed) return;

    final index = _books.indexWhere((item) => item.id == book.id);
    if (index == -1) return;

    final updated = List<Book>.from(_books);
    updated[index] = book.copyWith(updatedAt: DateTime.now());
    _books = updated;
    _notifySafely();
  }

  Future<void> delete(String id) async {
    await _simulateWriteDelay();
    if (_disposed) return;

    _books = _books.where((book) => book.id != id).toList();
    _notifySafely();
  }

  Future<void> _simulateWriteDelay() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (_disposed) return;
    if (_failNextWrite) {
      _failNextWrite = false;
      throw Exception('Gagal menyimpan');
    }
  }

  void resetLookup({bool notify = true}) {
    _lookupTimer?.cancel();
    if (_pendingLookup != null && !_pendingLookup!.isCompleted) {
      _pendingLookup!.complete();
    }
    _lookupStatus = LookupStatus.idle;
    _lookupResult = null;
    _lookupError = null;
    if (notify) {
      _notifySafely();
    }
  }

  Future<void> search(String query) {
    return _performLookup(rawInput: query, isIsbn: false);
  }

  Future<void> fetchByIsbn(String isbn) {
    return _performLookup(rawInput: isbn, isIsbn: true);
  }

  Future<void> _performLookup({
    required String rawInput,
    required bool isIsbn,
  }) {
    if (_disposed) return Future<void>.value();

    _lookupTimer?.cancel();
    if (_pendingLookup != null && !_pendingLookup!.isCompleted) {
      _pendingLookup!.complete();
    }
    final completer = Completer<void>();
    _pendingLookup = completer;

    _lookupStatus = LookupStatus.loading;
    _lookupResult = null;
    _lookupError = null;
    _notifySafely();

    _lookupTimer = Timer(const Duration(milliseconds: 800), () {
      if (_disposed) {
        if (!completer.isCompleted) completer.complete();
        return;
      }

      final trimmed = rawInput.trim();
      final lower = trimmed.toLowerCase();
      final normalizedIsbn = normalizeIsbn(trimmed);
      final now = DateTime.now();

      if (lower.contains('error')) {
        _lookupStatus = LookupStatus.error;
        _lookupError = 'Gagal terhubung. Periksa koneksi internet.';
      } else if (lower.contains('zzz') || normalizedIsbn == '9781234567897') {
        _lookupStatus = LookupStatus.notFound;
      } else if (normalizedIsbn == '9780735211292' ||
          lower.contains('atomic')) {
        _lookupStatus = LookupStatus.success;
        _lookupResult = Book(
          id: 'lookup-atomic',
          title: 'Atomic Habits',
          author: 'James Clear',
          isbn: '9780735211292',
          description: 'Cara mudah dan terbukti untuk membentuk kebiasaan baik dan menghilangkan kebiasaan buruk.',
          createdAt: now,
          updatedAt: now,
        );
      } else if (normalizedIsbn == '9780132350884') {
        _lookupStatus = LookupStatus.success;
        _lookupResult = Book(
          id: 'lookup-clean-code',
          title: 'Clean Code',
          author: 'Robert C. Martin',
          isbn: '9780132350884',
          description: 'Panduan praktis menulis kode yang bersih, mudah dibaca, dan mudah dirawat.',
          createdAt: now,
          updatedAt: now,
        );
      } else {
        final fallbackTitle = trimmed.isEmpty
            ? 'Buku Contoh'
            : (isIsbn ? 'Buku ISBN $normalizedIsbn' : trimmed);
        _lookupStatus = LookupStatus.success;
        _lookupResult = Book(
          id: 'lookup-example',
          title: fallbackTitle,
          author: 'Penulis Contoh',
          isbn: isIsbn ? normalizedIsbn : null,
          description: 'Ringkasan contoh dari pencarian Google Books.',
          createdAt: now,
          updatedAt: now,
        );
      }

      _notifySafely();
      if (!completer.isCompleted) {
        completer.complete();
      }
    });

    return completer.future;
  }

  Future<void> refresh() {
    if (_disposed) return Future<void>.value();
    _status = BookStatus.loading;
    _error = null;
    _notifySafely();
    return _scheduleLoad(const Duration(milliseconds: 700), isInitial: false);
  }

  Future<void> _scheduleLoad(Duration delay, {required bool isInitial}) {
    _loadTimer?.cancel();
    if (_pendingRefresh != null && !_pendingRefresh!.isCompleted) {
      _pendingRefresh!.complete();
    }
    final completer = Completer<void>();
    _pendingRefresh = completer;

    _loadTimer = Timer(delay, () {
      if (_disposed) {
        if (!completer.isCompleted) completer.complete();
        return;
      }

      if (_failNextLoad) {
        _failNextLoad = false;
        _status = BookStatus.error;
        _error = 'Tidak dapat memuat katalog. Periksa koneksi internet.';
      } else {
        if (isInitial || !_hasInitialData) {
          _books = buildFakeBooks();
          _hasInitialData = true;
        }
        _status = BookStatus.ready;
        _error = null;
      }

      _notifySafely();
      if (!completer.isCompleted) {
        completer.complete();
      }
    });

    return completer.future;
  }

  /// Pengait uji: gagalkan pemuatan berikutnya saat [refresh] dipanggil.
  void debugFailNextLoad() {
    _failNextLoad = true;
  }

  /// Pengait uji: gagalkan operasi tulis berikutnya (`add`, `update`, `delete`, `setBorrowed`).
  void debugFailNextWrite() {
    _failNextWrite = true;
  }

  /// Pengait uji: kosongkan seluruh daftar buku sementara.
  void debugClear() {
    _loadTimer?.cancel();
    _books = const [];
    _hasInitialData = true;
    _status = BookStatus.ready;
    _error = null;
    _notifySafely();
  }

  /// Pengait uji: pulihkan daftar buku palsu.
  void debugRestore() {
    _loadTimer?.cancel();
    _books = buildFakeBooks();
    _hasInitialData = true;
    _status = BookStatus.ready;
    _error = null;
    _notifySafely();
  }

  /// Pengait uji: ubah status sinkronisasi yang ditampilkan di Beranda.
  void debugSetSync(SyncState value) {
    if (_syncState == value) return;
    _syncState = value;
    _notifySafely();
  }

  @override
  void dispose() {
    _disposed = true;
    _loadTimer?.cancel();
    _lookupTimer?.cancel();
    if (_pendingRefresh != null && !_pendingRefresh!.isCompleted) {
      _pendingRefresh!.complete();
    }
    if (_pendingLookup != null && !_pendingLookup!.isCompleted) {
      _pendingLookup!.complete();
    }
    super.dispose();
  }
}
