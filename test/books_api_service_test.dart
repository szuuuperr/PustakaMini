import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pustaka_mini/services/books_api_service.dart';

void main() {
  group('BooksApiService - search', () {
    test('mengembalikan null jika query kosong', () async {
      var requestCalled = false;

      final client = MockClient((request) async {
        requestCalled = true;
        return http.Response('{}', 200);
      });

      final service = BooksApiService(client: client);

      final result = await service.search('   ');

      expect(result, isNull);
      expect(requestCalled, isFalse);

      service.dispose();
    });

    test('berhasil mengambil informasi buku dari JSON', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'Flutter');
        expect(request.url.queryParameters['maxResults'], '10');

        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'book123',
                'volumeInfo': {
                  'title': 'Belajar Flutter',
                  'authors': ['Andi', 'Budi'],
                  'description': 'Buku belajar Flutter.',
                  'industryIdentifiers': [
                    {'type': 'ISBN_13', 'identifier': '9780306406157'},
                  ],
                  'imageLinks': {'thumbnail': 'http://example.com/cover.jpg'},
                },
              },
            ],
          }),
          200,
        );
      });

      final service = BooksApiService(client: client);

      final book = await service.search('Flutter');

      expect(book, isNotNull);
      expect(book!.id, 'book123');
      expect(book.title, 'Belajar Flutter');
      expect(book.author, 'Andi, Budi');
      expect(book.isbn, '9780306406157');
      expect(book.description, 'Buku belajar Flutter.');
      expect(book.coverUrl, 'https://example.com/cover.jpg');

      service.dispose();
    });

    test('menggunakan penulis default jika authors tidak tersedia', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'book456',
                'volumeInfo': {'title': 'Buku Tanpa Penulis'},
              },
            ],
          }),
          200,
        );
      });

      final service = BooksApiService(client: client);

      final book = await service.search('Buku');

      expect(book, isNotNull);
      expect(book!.author, 'Penulis tidak diketahui');

      service.dispose();
    });

    test('mengembalikan null jika buku tidak ditemukan', () async {
      final client = MockClient((request) async {
        return http.Response(jsonEncode({'totalItems': 0}), 200);
      });

      final service = BooksApiService(client: client);

      final result = await service.search('Buku tidak ada');

      expect(result, isNull);

      service.dispose();
    });

    test('menambahkan API key ke parameter permintaan bila tersedia', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['key'], 'kunci-uji');
        return http.Response(jsonEncode({'totalItems': 0}), 200);
      });

      final service = BooksApiService(client: client, apiKey: 'kunci-uji');

      await service.search('Flutter');

      service.dispose();
    });

    test('memakai cache untuk kueri yang sama', () async {
      var requestCount = 0;

      final client = MockClient((request) async {
        requestCount++;
        return http.Response(jsonEncode({'totalItems': 0}), 200);
      });

      final service = BooksApiService(client: client);

      await service.search('Flutter');
      await service.search('Flutter');

      expect(requestCount, 1);

      service.dispose();
    });
  });

  group('BooksApiService - fetchByIsbn', () {
    test('berhasil mencari buku menggunakan ISBN-10', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['q'], 'isbn:9780306406157');

        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'isbn123',
                'volumeInfo': {
                  'title': 'Buku ISBN',
                  'authors': ['Penulis'],
                },
              },
            ],
          }),
          200,
        );
      });

      final service = BooksApiService(client: client);

      final book = await service.fetchByIsbn('0-306-40615-2');

      expect(book, isNotNull);
      expect(book!.title, 'Buku ISBN');

      service.dispose();
    });

    test('menolak ISBN yang tidak valid', () async {
      var requestCalled = false;

      final client = MockClient((request) async {
        requestCalled = true;
        return http.Response('{}', 200);
      });

      final service = BooksApiService(client: client);

      expect(() => service.fetchByIsbn('12345'), throwsFormatException);

      expect(requestCalled, isFalse);

      service.dispose();
    });
  });

  group('BooksApiService - error handling', () {
    test('menangani HTTP 429', () async {
      final client = MockClient((request) async {
        return http.Response('{}', 429);
      });

      final service = BooksApiService(client: client);

      expect(
        () => service.search('Flutter'),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Batas permintaan Google Books'),
          ),
        ),
      );

      service.dispose();
    });

    test('menangani respons JSON yang tidak valid', () async {
      final client = MockClient((request) async {
        return http.Response('bukan json', 200);
      });

      final service = BooksApiService(client: client);

      expect(() => service.search('Flutter'), throwsFormatException);

      service.dispose();
    });
  });
}
