// SEMENTARA: dihapus saat integrasi; diganti kelas/fungsi asli (Orang 2/3).

/// Membuang spasi dan tanda hubung, serta mengubah ISBN-10 valid menjadi ISBN-13 berawalan 978.
String normalizeIsbn(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
  if (RegExp(r'^\d{9}[\dX]$').hasMatch(cleaned) && _isValidIsbn10(cleaned)) {
    final prefix = '978${cleaned.substring(0, 9)}';
    final checkDigit = _computeIsbn13CheckDigit(prefix);
    return '$prefix$checkDigit';
  }
  return cleaned;
}

/// Memeriksa apakah [isbn] merupakan ISBN-13 valid (13 digit, awalan 978/979, checksum benar).
bool isValidIsbn13(String isbn) {
  if (!RegExp(r'^(978|979)\d{10}$').hasMatch(isbn)) {
    return false;
  }
  final expectedCheck = _computeIsbn13CheckDigit(isbn.substring(0, 12));
  return int.parse(isbn[12]) == expectedCheck;
}

bool _isValidIsbn10(String isbn10) {
  var sum = 0;
  for (var i = 0; i < 9; i++) {
    sum += int.parse(isbn10[i]) * (10 - i);
  }
  final last = isbn10[9] == 'X' ? 10 : int.parse(isbn10[9]);
  sum += last;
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
