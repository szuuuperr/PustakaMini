/// Model buku PustakaMini.
///
/// Dipakai bersama oleh lapisan UI, provider, repository, Firestore, dan SQLite.
/// [Book.fromJson]/[Book.fromMap] menerima nilai tanggal berupa [DateTime],
/// milidetik (`int`), string ISO-8601, atau `Timestamp` Firestore. [toMap]
/// mengembalikan peta siap tulis ke Firestore; plugin cloud_firestore
/// mengonversi nilai [DateTime] menjadi `Timestamp` secara otomatis.
class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    this.coverUrl,
    this.isbn,
    this.description,
    this.notes,
    this.isBorrowed = false,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Membuat [Book] dari dokumen Firestore atau baris SQLite.
  ///
  /// Kolom tambahan seperti `ownerUid` dan `synced` pada SQLite diabaikan.
  factory Book.fromJson(Map<String, dynamic> json) {
    final createdAt = _readDate(json['createdAt']) ?? DateTime.now();
    return Book(
      id: _readString(json['id']) ?? '',
      title: _readString(json['title']) ?? '',
      author: _readString(json['author']) ?? '',
      coverUrl: _readString(json['coverUrl']),
      isbn: _readString(json['isbn']),
      description: _readString(json['description']),
      notes: _readString(json['notes']),
      isBorrowed: _readBool(json['isBorrowed']),
      isFavorite: _readBool(json['isFavorite']),
      createdAt: createdAt,
      updatedAt: _readDate(json['updatedAt']) ?? createdAt,
    );
  }

  /// Alias [Book.fromJson] untuk pemetaan baris basis data lokal.
  factory Book.fromMap(Map<String, dynamic> map) => Book.fromJson(map);

  final String id;
  final String title;
  final String author;
  final String? coverUrl;
  final String? isbn;
  final String? description;
  final String? notes;
  final bool isBorrowed;
  final bool isFavorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Menyalin buku dengan sebagian field diganti.
  ///
  /// Catatan: parameter `null` berarti "pertahankan nilai lama"; untuk
  /// mengosongkan field opsional, setel nilainya menjadi string kosong.
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? coverUrl,
    String? isbn,
    String? description,
    String? notes,
    bool? isBorrowed,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      coverUrl: coverUrl ?? this.coverUrl,
      isbn: isbn ?? this.isbn,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      isBorrowed: isBorrowed ?? this.isBorrowed,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Peta data untuk dokumen Firestore `users/{uid}/books/{id}`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'author': author,
      'coverUrl': coverUrl,
      'isbn': isbn,
      'description': description,
      'notes': notes,
      'isBorrowed': isBorrowed,
      'isFavorite': isFavorite,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book &&
        other.id == id &&
        other.title == title &&
        other.author == author &&
        other.coverUrl == coverUrl &&
        other.isbn == isbn &&
        other.description == description &&
        other.notes == notes &&
        other.isBorrowed == isBorrowed &&
        other.isFavorite == isFavorite &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    author,
    coverUrl,
    isbn,
    description,
    notes,
    isBorrowed,
    isFavorite,
    createdAt,
    updatedAt,
  );

  @override
  String toString() => 'Book(id: $id, title: $title, author: $author)';
}

String? _readString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

bool _readBool(Object? value, {bool fallback = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase();
    return normalized == 'true' || normalized == '1';
  }
  return fallback;
}

DateTime? _readDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  // Objek Timestamp Firestore menyediakan toDate(); dicek tanpa impor
  // cloud_firestore agar model tetap ringan.
  try {
    final dynamic timestamp = value;
    final dynamic date = timestamp.toDate();
    if (date is DateTime) return date;
  } catch (_) {
    // Nilai bukan Timestamp yang dikenal; abaikan.
  }
  return null;
}
