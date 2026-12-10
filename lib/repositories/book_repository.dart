import '../models/book.dart';
import '../services/firestore_service.dart';
import '../services/local_db_service.dart';

/// Menggabungkan Cloud Firestore (sumber utama) dengan cache SQLite.
///
/// Strategi:
/// - Semua tulisan disimpan ke SQLite lebih dulu dengan status belum tersinkron,
///   lalu dicoba dikirim ke Firestore. Bila gagal (offline), data tetap tampil
///   dan akan dikirim pada [syncBooks] berikutnya.
/// - Bacaan selalu tersedia dari SQLite; [syncBooks] menyegarkan cache dari
///   Firestore dan menyelaraskan penghapusan.
class BookRepository {
  BookRepository({FirestoreService? firestore, LocalDbService? localDb})
    : _firestore = firestore ?? FirestoreService(),
      _localDb = localDb ?? LocalDbService();

  final FirestoreService _firestore;
  final LocalDbService _localDb;

  /// Membaca katalog dari cache lokal tanpa menyentuh jaringan.
  Future<List<Book>> getCachedBooks(String ownerUid) {
    return _localDb.getBooks(ownerUid);
  }

  /// Mengambil satu buku: cache dulu, lalu Firestore bila belum ada.
  Future<Book?> getBook(String ownerUid, String bookId) async {
    final cached = await _localDb.getBook(ownerUid, bookId);
    if (cached != null) return cached;

    try {
      final remote = await _firestore.fetchBook(ownerUid, bookId);
      if (remote != null) {
        await _localDb.upsert(ownerUid, remote, synced: true);
      }
      return remote;
    } catch (_) {
      return null;
    }
  }

  /// Sinkronisasi dua arah.
  ///
  /// 1. Kirim perubahan lokal yang tertunda (termasuk hapus tertunda).
  /// 2. Tarik seluruh buku dari Firestore dan perbarui cache.
  /// 3. Hapus baris cache tersinkron yang sudah tidak ada di server.
  ///
  /// Melempar exception bila Firestore tidak dapat dihubungi; cache lokal tetap
  /// utuh dan pemanggil dapat menandai status "offline".
  Future<List<Book>> syncBooks(String ownerUid) async {
    await _pushPendingChanges(ownerUid);

    final remoteBooks = await _firestore.fetchBooks(ownerUid);
    await _localDb.upsertAll(ownerUid, remoteBooks, synced: true);

    final remoteIds = remoteBooks.map((book) => book.id).toSet();
    await _localDb.removeSyncedNotIn(ownerUid, remoteIds);

    return _localDb.getBooks(ownerUid);
  }

  /// Menambah buku. ID dokumen dibuatkan bila [book] belum punya ID.
  ///
  /// Mengembalikan `true` bila perubahan langsung tersinkron ke Firestore.
  Future<bool> addBook(String ownerUid, Book book) async {
    final now = DateTime.now();
    final id = book.id.trim().isEmpty
        ? _firestore.newBookId(ownerUid)
        : book.id;
    final prepared = book.copyWith(id: id, updatedAt: now);

    await _localDb.upsert(ownerUid, prepared, synced: false);
    return _pushBook(ownerUid, prepared);
  }

  /// Mengubah buku yang sudah ada.
  ///
  /// Mengembalikan `true` bila perubahan langsung tersinkron ke Firestore.
  Future<bool> updateBook(String ownerUid, Book book) async {
    final prepared = book.copyWith(updatedAt: DateTime.now());
    await _localDb.upsert(ownerUid, prepared, synced: false);
    return _pushBook(ownerUid, prepared);
  }

  /// Mengubah status favorit; `true` bila langsung tersinkron.
  Future<bool> setFavorite(String ownerUid, String bookId, bool value) {
    return _mutate(
      ownerUid,
      bookId,
      (book) => book.copyWith(isFavorite: value, updatedAt: DateTime.now()),
    );
  }

  /// Mengubah status dipinjam; `true` bila langsung tersinkron.
  Future<bool> setBorrowed(String ownerUid, String bookId, bool value) {
    return _mutate(
      ownerUid,
      bookId,
      (book) => book.copyWith(isBorrowed: value, updatedAt: DateTime.now()),
    );
  }

  /// Menghapus buku (cache langsung, lalu Firestore).
  ///
  /// Saat offline, baris ditandai tombstone agar tidak muncul kembali dan akan
  /// dihapus di server pada [syncBooks] berikutnya.
  /// Mengembalikan `true` bila penghapusan langsung tersinkron.
  Future<bool> deleteBook(String ownerUid, String bookId) async {
    await _localDb.markDeleted(ownerUid, bookId);
    try {
      await _firestore.deleteBook(ownerUid, bookId);
      await _localDb.delete(ownerUid, bookId);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mencari buku dengan ISBN yang sama (untuk peringatan duplikat).
  Future<Book?> findByIsbn(
    String ownerUid,
    String isbn, {
    String? excludeId,
  }) async {
    final target = _normalizeIsbn(isbn);
    if (target.isEmpty) return null;

    final books = await _localDb.getBooks(ownerUid);
    for (final book in books) {
      if (excludeId != null && book.id == excludeId) continue;
      final stored = book.isbn;
      if (stored == null) continue;
      if (_normalizeIsbn(stored) == target) return book;
    }
    return null;
  }

  /// `true` bila masih ada perubahan lokal yang belum terkirim.
  Future<bool> hasPendingChanges(String ownerUid) {
    return _localDb.hasPendingChanges(ownerUid);
  }

  /// Menghapus cache lokal pengguna (dipanggil saat logout).
  Future<void> clearUserData(String ownerUid) {
    return _localDb.clearForUser(ownerUid);
  }

  /// Menutup koneksi cache lokal.
  Future<void> close() => _localDb.close();

  Future<void> _pushPendingChanges(String ownerUid) async {
    final deletedIds = await _localDb.getPendingDeleteIds(ownerUid);
    for (final id in deletedIds) {
      await _firestore.deleteBook(ownerUid, id);
      await _localDb.delete(ownerUid, id);
    }

    final pendingBooks = await _localDb.getPendingBooks(ownerUid);
    for (final book in pendingBooks) {
      await _firestore.setBook(ownerUid, book);
      await _localDb.markSynced(ownerUid, book.id);
    }
  }

  Future<bool> _mutate(
    String ownerUid,
    String bookId,
    Book Function(Book) transform,
  ) async {
    final current = await _localDb.getBook(ownerUid, bookId);
    if (current == null) return false;

    final updated = transform(current);
    await _localDb.upsert(ownerUid, updated, synced: false);
    return _pushBook(ownerUid, updated);
  }

  Future<bool> _pushBook(String ownerUid, Book book) async {
    try {
      await _firestore.setBook(ownerUid, book);
      await _localDb.markSynced(ownerUid, book.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  String _normalizeIsbn(String value) {
    return value.replaceAll(RegExp(r'[^0-9Xx]'), '').toUpperCase();
  }
}
