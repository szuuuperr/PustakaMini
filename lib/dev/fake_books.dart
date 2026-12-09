// SEMENTARA: dihapus saat integrasi dengan models/book.dart (Orang 2).

import 'book_stub.dart';

/// Membangun daftar enam buku palsu dengan kasus uji yang beragam untuk galeri widget.
List<Book> buildFakeBooks() {
  final now = DateTime(2026, 12, 9, 19);

  return [
    Book(
      id: 'fake-1',
      title: 'Clean Code',
      author: 'Robert C. Martin',
      isbn: '9780132350884',
      description: 'Panduan praktis menulis kode yang bersih, mudah dibaca, dan mudah dirawat.',
      isBorrowed: false,
      isFavorite: true,
      createdAt: now,
      updatedAt: now,
    ),
    Book(
      id: 'fake-2',
      title: 'Laskar Pelangi',
      author: 'Andrea Hirata',
      isbn: '9789793062792',
      isBorrowed: true,
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
    ),
    Book(
      id: 'fake-3',
      title: 'Pemrograman Aplikasi Mobile dengan Flutter dan Dart untuk Pemula hingga Mahir',
      author: 'Prof. Dr. Rahmad Hidayatullah Kusumawardhana, M.Kom.',
      isBorrowed: false,
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
    ),
    Book(
      id: 'fake-4',
      title: 'Bumi Manusia',
      author: 'Pramoedya Ananta Toer',
      coverUrl: 'https://invalid.example.test/sampul-tidak-ada.jpg',
      isBorrowed: false,
      isFavorite: true,
      createdAt: now,
      updatedAt: now,
    ),
    Book(
      id: 'fake-5',
      title: 'Filosofi Teras',
      author: 'Henry Manampiring',
      coverUrl: 'http://invalid.example.test/sampul-http.jpg',
      isBorrowed: false,
      isFavorite: false,
      createdAt: now,
      updatedAt: now,
    ),
    Book(
      id: 'fake-6',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      isBorrowed: true,
      isFavorite: true,
      createdAt: now,
      updatedAt: now,
    ),
  ];
}
