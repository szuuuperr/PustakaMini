import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/book.dart';

/// Akses Cloud Firestore untuk PustakaMini.
///
/// Struktur data:
/// - `users/{uid}`                 -> profil [AppUser]
/// - `users/{uid}/books/{bookId}`  -> [Book]
///
/// Pastikan `Firebase.initializeApp()` sudah dipanggil sebelum instance kelas
/// ini dibuat.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> booksRef(String uid) =>
      userDoc(uid).collection('books');

  /// ID dokumen baru untuk buku (dipakai bersama oleh SQLite dan Firestore).
  String newBookId(String uid) => booksRef(uid).doc().id;

  /// Mengambil profil pengguna, atau `null` bila dokumen belum ada.
  Future<AppUser?> fetchProfile(String uid) async {
    final snapshot = await userDoc(uid).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return AppUser.fromJson(data, uid: uid);
  }

  /// Menyimpan/memperbarui profil pengguna.
  Future<void> saveProfile(AppUser user) {
    return userDoc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  /// Mengambil seluruh buku pengguna, terbaru lebih dulu.
  Future<List<Book>> fetchBooks(String uid) async {
    final snapshot = await booksRef(uid).get();
    final books = snapshot.docs
        .map((doc) => Book.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
    _sortNewestFirst(books);
    return books;
  }

  /// Mengambil satu buku; `null` bila tidak ditemukan.
  Future<Book?> fetchBook(String uid, String bookId) async {
    final snapshot = await booksRef(uid).doc(bookId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return Book.fromJson({...data, 'id': snapshot.id});
  }

  /// Memantau perubahan katalog secara real-time.
  Stream<List<Book>> watchBooks(String uid) {
    return booksRef(uid).snapshots().map((snapshot) {
      final books = snapshot.docs
          .map((doc) => Book.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
      _sortNewestFirst(books);
      return books;
    });
  }

  /// Menulis penuh satu buku (membuat atau menimpa dokumen).
  Future<void> setBook(String uid, Book book) {
    return booksRef(uid).doc(book.id).set(book.toMap());
  }

  /// Memperbarui sebagian field buku (dipakai untuk toggle cepat).
  Future<void> updateBookFields(
    String uid,
    String bookId,
    Map<String, dynamic> fields,
  ) {
    return booksRef(uid).doc(bookId).update(fields);
  }

  /// Menghapus buku dari Firestore.
  Future<void> deleteBook(String uid, String bookId) {
    return booksRef(uid).doc(bookId).delete();
  }

  void _sortNewestFirst(List<Book> books) {
    books.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
