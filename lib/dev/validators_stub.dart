// SEMENTARA: dihapus saat integrasi; diganti kelas asli Orang 2/3.

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateRequired(String? v, String label) {
  if (v == null || v.trim().isEmpty) {
    return '$label wajib diisi';
  }
  return null;
}

String? validateEmail(String? v) {
  final trimmed = v?.trim() ?? '';
  if (trimmed.isEmpty) {
    return 'Email wajib diisi';
  }
  if (!_emailPattern.hasMatch(trimmed)) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validateNewPassword(String? v) {
  if (v == null || v.isEmpty) {
    return 'Kata sandi wajib diisi';
  }
  if (v.length < 6) {
    return 'Minimal 6 karakter';
  }
  return null;
}

String? validateConfirm(String? v, String asli) {
  if (v != asli) {
    return 'Kata sandi tidak sama';
  }
  if (v == null || v.isEmpty) {
    return 'Kata sandi tidak sama';
  }
  return null;
}
