// SEMENTARA: dihapus saat integrasi dengan models/book.dart (Orang 2).

/// Model buku sementara untuk pengembangan UI langkah 5 sebelum `models/book.dart` tersedia.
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
}
