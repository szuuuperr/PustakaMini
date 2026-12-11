/// Validator formulir yang dipakai bersama oleh layar Masuk, Registrasi,
/// dan formulir buku.
final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Memastikan [value] tidak kosong.
String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) {
    return '$label wajib diisi';
  }
  return null;
}

/// Memvalidasi format alamat email.
String? validateEmail(String? value) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) {
    return 'Email wajib diisi';
  }
  if (!_emailPattern.hasMatch(trimmed)) {
    return 'Format email tidak valid';
  }
  return null;
}

/// Memvalidasi kata sandi baru (minimal 6 karakter).
String? validateNewPassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Kata sandi wajib diisi';
  }
  if (value.length < 6) {
    return 'Minimal 6 karakter';
  }
  return null;
}

/// Memastikan konfirmasi kata sandi sama dengan [original].
String? validateConfirm(String? value, String original) {
  if (value == null || value.isEmpty || value != original) {
    return 'Kata sandi tidak sama';
  }
  return null;
}
