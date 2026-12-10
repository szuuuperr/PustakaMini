/// Menghapus spasi dan tanda hubung serta mengubah ISBN-10 valid
/// menjadi ISBN-13 dengan awalan 978.
String normalizeIsbn(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  if (RegExp(r'^\d{9}[\dX]$').hasMatch(cleaned) && _isValidIsbn10(cleaned)) {
    final prefix = '978${cleaned.substring(0, 9)}';
    return '$prefix${_computeIsbn13CheckDigit(prefix)}';
  }

  return cleaned;
}

/// Memeriksa ISBN-13, termasuk awalan dan digit pemeriksanya.
bool isValidIsbn13(String isbn) {
  if (!RegExp(r'^(978|979)\d{10}$').hasMatch(isbn)) {
    return false;
  }

  final expected = _computeIsbn13CheckDigit(isbn.substring(0, 12));
  return int.parse(isbn[12]) == expected;
}

/// Memeriksa ISBN-10 beserta checksum.
bool isValidIsbn10(String isbn) {
  final cleaned = isbn.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  if (!RegExp(r'^\d{9}[\dX]$').hasMatch(cleaned)) {
    return false;
  }
  return _isValidIsbn10(cleaned);
}

bool _isValidIsbn10(String isbn) {
  var sum = 0;

  for (var i = 0; i < 9; i++) {
    sum += int.parse(isbn[i]) * (10 - i);
  }

  sum += isbn[9] == 'X' ? 10 : int.parse(isbn[9]);
  return sum % 11 == 0;
}

int _computeIsbn13CheckDigit(String first12Digits) {
  var sum = 0;

  for (var i = 0; i < 12; i++) {
    final digit = int.parse(first12Digits[i]);
    sum += digit * (i.isEven ? 1 : 3);
  }

  return (10 - (sum % 10)) % 10;
}
