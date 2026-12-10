import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';

/// Cache lokal SQLite untuk katalog buku.
///
/// Tabel `books` menyimpan kolom model [Book] ditambah `ownerUid` (pemisah
/// data antar akun) dan `synced`:
/// - `0` = perubahan lokal belum terkirim ke Firestore,
/// - `1` = sudah tersinkron,
/// - `2` = penanda hapus (tombstone) yang belum terkirim.
///
/// Tombstone menjaga agar buku yang dihapus saat offline tidak muncul kembali
/// ketika sinkronisasi berikutnya menarik data dari Firestore.
class LocalDbService {
  LocalDbService({this.databasePath});

  static const String _dbName = 'pustaka_mini.db';
  static const String _table = 'books';
  static const int _schemaVersion = 1;

  static const int _pending = 0;
  static const int _synced = 1;
  static const int _deleted = 2;

  final String? databasePath;
  Database? _db;
  Future<Database>? _opening;

  /// Database siap pakai; dibuka sekali lalu dipakai ulang.
  Future<Database> get database async {
    final db = _db;
    if (db != null && db.isOpen) return db;

    final existing = _opening;
    if (existing != null) return existing;

    final opening = _open();
    _opening = opening;
    try {
      final opened = await opening;
      _db = opened;
      return opened;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _open() async {
    final path = databasePath ?? p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: _schemaVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id TEXT NOT NULL,
            ownerUid TEXT NOT NULL,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            coverUrl TEXT,
            isbn TEXT,
            description TEXT,
            notes TEXT,
            isBorrowed INTEGER NOT NULL DEFAULT 0,
            isFavorite INTEGER NOT NULL DEFAULT 0,
            createdAt INTEGER NOT NULL,
            updatedAt INTEGER NOT NULL,
            synced INTEGER NOT NULL DEFAULT $_pending,
            PRIMARY KEY (ownerUid, id)
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_${_table}_owner ON $_table (ownerUid, createdAt)',
        );
      },
    );
  }

  /// Menyimpan satu buku (insert atau replace) untuk pemilik [ownerUid].
  Future<void> upsert(
    String ownerUid,
    Book book, {
    required bool synced,
  }) async {
    final db = await database;
    await db.insert(
      _table,
      _toRow(ownerUid, book, synced: synced),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Menyimpan banyak buku sekaligus dalam satu batch.
  Future<void> upsertAll(
    String ownerUid,
    Iterable<Book> books, {
    required bool synced,
  }) async {
    if (books.isEmpty) return;
    final db = await database;
    final batch = db.batch();
    for (final book in books) {
      batch.insert(
        _table,
        _toRow(ownerUid, book, synced: synced),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Seluruh buku aktif milik pengguna (tanpa tombstone), terbaru lebih dulu.
  Future<List<Book>> getBooks(String ownerUid) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'ownerUid = ? AND synced != ?',
      whereArgs: [ownerUid, _deleted],
      orderBy: 'createdAt DESC',
    );
    return rows.map(_fromRow).toList();
  }

  /// Satu buku berdasarkan [id]; `null` bila tidak ada atau sudah dihapus.
  Future<Book?> getBook(String ownerUid, String id) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'ownerUid = ? AND id = ? AND synced != ?',
      whereArgs: [ownerUid, id, _deleted],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _fromRow(rows.first);
  }

  /// Buku dengan perubahan lokal yang belum terkirim ke Firestore.
  Future<List<Book>> getPendingBooks(String ownerUid) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: 'ownerUid = ? AND synced = ?',
      whereArgs: [ownerUid, _pending],
      orderBy: 'updatedAt ASC',
    );
    return rows.map(_fromRow).toList();
  }

  /// ID buku yang dihapus saat offline dan masih menunggu dihapus di server.
  Future<List<String>> getPendingDeleteIds(String ownerUid) async {
    final db = await database;
    final rows = await db.query(
      _table,
      columns: ['id'],
      where: 'ownerUid = ? AND synced = ?',
      whereArgs: [ownerUid, _deleted],
    );
    return rows.map((row) => row['id'] as String).toList();
  }

  /// Menandai satu buku sudah tersinkron.
  Future<void> markSynced(String ownerUid, String id) async {
    final db = await database;
    await db.update(
      _table,
      {'synced': _synced},
      where: 'ownerUid = ? AND id = ?',
      whereArgs: [ownerUid, id],
    );
  }

  /// Menandai buku sebagai tombstone (hapus tertunda).
  Future<void> markDeleted(String ownerUid, String id) async {
    final db = await database;
    await db.update(
      _table,
      {'synced': _deleted},
      where: 'ownerUid = ? AND id = ?',
      whereArgs: [ownerUid, id],
    );
  }

  /// Menghapus baris buku secara permanen dari cache.
  Future<void> delete(String ownerUid, String id) async {
    final db = await database;
    await db.delete(
      _table,
      where: 'ownerUid = ? AND id = ?',
      whereArgs: [ownerUid, id],
    );
  }

  /// Menghapus baris tersinkron yang tidak ada lagi di server.
  ///
  /// Baris lokal yang masih menunggu (pending/tombstone) tidak disentuh.
  Future<void> removeSyncedNotIn(String ownerUid, Set<String> keepIds) async {
    final db = await database;
    final rows = await db.query(
      _table,
      columns: ['id'],
      where: 'ownerUid = ? AND synced = ?',
      whereArgs: [ownerUid, _synced],
    );
    if (rows.isEmpty) return;

    final batch = db.batch();
    var hasDeletions = false;
    for (final row in rows) {
      final id = row['id'] as String;
      if (keepIds.contains(id)) continue;
      batch.delete(
        _table,
        where: 'ownerUid = ? AND id = ?',
        whereArgs: [ownerUid, id],
      );
      hasDeletions = true;
    }
    if (hasDeletions) {
      await batch.commit(noResult: true);
    }
  }

  /// `true` bila masih ada perubahan lokal (termasuk hapus tertunda).
  Future<bool> hasPendingChanges(String ownerUid) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $_table WHERE ownerUid = ? AND synced != ?',
        [ownerUid, _synced],
      ),
    );
    return (count ?? 0) > 0;
  }

  /// Menghapus seluruh data cache milik satu pengguna (dipakai saat logout).
  Future<void> clearForUser(String ownerUid) async {
    final db = await database;
    await db.delete(_table, where: 'ownerUid = ?', whereArgs: [ownerUid]);
  }

  /// Menutup koneksi basis data.
  Future<void> close() async {
    final db = _db;
    _db = null;
    _opening = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }

  Map<String, Object?> _toRow(
    String ownerUid,
    Book book, {
    required bool synced,
  }) {
    return <String, Object?>{
      'id': book.id,
      'ownerUid': ownerUid,
      'title': book.title,
      'author': book.author,
      'coverUrl': book.coverUrl,
      'isbn': book.isbn,
      'description': book.description,
      'notes': book.notes,
      'isBorrowed': book.isBorrowed ? 1 : 0,
      'isFavorite': book.isFavorite ? 1 : 0,
      'createdAt': book.createdAt.millisecondsSinceEpoch,
      'updatedAt': book.updatedAt.millisecondsSinceEpoch,
      'synced': synced ? _synced : _pending,
    };
  }

  Book _fromRow(Map<String, Object?> row) => Book.fromJson(row);
}
