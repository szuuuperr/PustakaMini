import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_mini/core/utils/isbn_utils.dart';

void main() {
  group('isValidIsbn10', () {
    test('menerima ISBN-10 yang valid', () {
      expect(isValidIsbn10('0306406152'), isTrue);
      expect(isValidIsbn10('080442957X'), isTrue);
    });

    test('menolak ISBN-10 yang tidak valid', () {
      expect(isValidIsbn10('0306406153'), isFalse);
      expect(isValidIsbn10('12345'), isFalse);
    });

    test('menerima ISBN-10 dengan spasi dan tanda hubung', () {
      expect(isValidIsbn10('0-306-40615-2'), isTrue);
      expect(isValidIsbn10('0 306 40615 2'), isTrue);
    });
  });

  group('isValidIsbn13', () {
    test('menerima ISBN-13 yang valid', () {
      expect(isValidIsbn13('9780306406157'), isTrue);
      expect(isValidIsbn13('9791090636071'), isTrue);
    });

    test('menolak ISBN-13 yang tidak valid', () {
      expect(isValidIsbn13('9780306406158'), isFalse);
      expect(isValidIsbn13('1234567890123'), isFalse);
      expect(isValidIsbn13('978030640615'), isFalse);
    });
  });

  group('normalizeIsbn', () {
    test('menghapus spasi dan tanda hubung', () {
      expect(normalizeIsbn('978-0-306-40615-7'), '9780306406157');
    });

    test('mengubah ISBN-10 valid menjadi ISBN-13', () {
      expect(normalizeIsbn('0306406152'), '9780306406157');
    });

    test('mengubah ISBN-10 dengan X menjadi ISBN-13', () {
      expect(normalizeIsbn('080442957X'), '9780804429573');
    });

    test('mengubah huruf menjadi kapital', () {
      expect(normalizeIsbn('080442957x'), '9780804429573');
    });

    test('tidak mengubah ISBN-10 yang tidak valid menjadi ISBN-13', () {
      expect(normalizeIsbn('0306406153'), '0306406153');
    });
  });
}
